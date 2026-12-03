class Booking < ApplicationRecord
  class InvalidRequest < StandardError; end
  class Unavailable < StandardError; end

  belongs_to :user
  belongs_to :event

  has_many :tickets, dependent: :restrict_with_error
  has_many :active_tickets, -> { where(cancelled_at: nil) },
           class_name: "Ticket",
           inverse_of: :booking

  after_update_commit :handle_waitlist_on_status_change, if: :saved_change_to_status?

  # Broadcast live seat count update whenever reserved_quantity changes:
  # - when a pending_payment booking is confirmed, expired or cancelled
  #   (tickets_sold handles the confirmed case via TicketTier, but expiry/cancel
  #    need this because reserved_quantity drops without touching tickets_sold)
  after_update_commit :broadcast_tier_seat_updates, if: :saved_change_to_status?

  # Also broadcast when a NEW pending_payment booking is created so viewers
  # immediately see the reserved seat disappear from the available count.
  after_create_commit :broadcast_tier_seat_updates, if: :pending_payment?

  has_many :booking_items, dependent: :restrict_with_error


  enum :status, {
    pending_payment: "pending_payment",
    confirmed: "confirmed",
    cancelled: "cancelled",
    expired: "expired"
  }, validate: true

  validates :total_cents,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0
            }

  validates :currency, inclusion: { in: [ "usd" ] }

  validates :expires_at, presence: true, if: :pending_payment?

  def self.place!(user:, event:, tickets_by_tier:)
    raise InvalidRequest, "Select at least one ticket tier" if tickets_by_tier.empty?
    if tickets_by_tier.values.any? { |quantity| quantity <= 0 }
      raise InvalidRequest, "Ticket quantities must be positive"
    end

    requested = tickets_by_tier
    raise InvalidRequest, "Not authorized" unless user&.persisted? && user.attendee? && !user.suspended?
    raise InvalidRequest, "Event not found" unless event&.persisted?

    transaction(requires_new: true) do
      event.lock!
    raise Unavailable, "Event not open" unless event.approved?

      tiers = event.ticket_tiers.where(id: requested.keys).order(:id).lock.to_a
      unless tiers.size == requested.size
        raise InvalidRequest, "Select ticket tiers belonging to this event"
      end

      tiers.each do |tier|
        next if requested.fetch(tier.id) <= tier.seats_left

        message = tier.sold_out? ? "Sold Out" : "Only #{tier.seats_left} seats available"
        raise Unavailable, "#{tier.name}: #{message}"
      end

      booking = create!(user: user, event: event)

      tiers.each do |tier|
        quantity = requested.fetch(tier.id)
        quantity.times { booking.tickets.create!(ticket_tier: tier) }
        tier.update!(tickets_sold: tier.tickets_sold + quantity)
      end

      booking
    end
  end

  def self.reserve!(user:, event:, tickets_by_tier:)
    unless user&.persisted? && user.attendee? && !user.suspended?
      raise InvalidRequest, "Not authorized"
    end

    raise InvalidRequest, "Event not found" unless event&.persisted?

    unless tickets_by_tier.is_a?(Hash) && tickets_by_tier.present?
      raise InvalidRequest, "Select at least one ticket tier"
    end

    valid_selection = tickets_by_tier.all? do |tier_id, quantity|
      tier_id.is_a?(Integer) &&
        tier_id.positive? &&
        quantity.is_a?(Integer) &&
        quantity.positive?
    end

    unless valid_selection
      raise InvalidRequest, "Ticket quantities and tier IDs must be positive integers"
    end

    transaction(requires_new: true) do
      event.lock!
      raise Unavailable, "Event not open" unless event.approved?

      tiers = event.ticket_tiers
                  .where(id: tickets_by_tier.keys)
                  .order(:id)
                  .lock
                  .to_a

      unless tiers.size == tickets_by_tier.size
        raise InvalidRequest, "Select ticket tiers belonging to this event"
      end

      tiers.each do |tier|
        quantity = tickets_by_tier.fetch(tier.id)
        next if quantity <= tier.seats_left

        message = tier.sold_out? ? "Sold Out" : "Only #{tier.seats_left} seats available"
        raise Unavailable, "#{tier.name}: #{message}"
      end

      total = tiers.sum do |tier|
        tier.price_cents * tickets_by_tier.fetch(tier.id)
      end

      free_booking = total.zero?

      booking = create!(
        user: user,
        event: event,
        status: free_booking ? :confirmed : :pending_payment,
        total_cents: total,
        currency: "usd",
        expires_at: free_booking ? nil : 35.minutes.from_now,
        confirmed_at: free_booking ? Time.current : nil
      )

      tiers.each do |tier|
        quantity = tickets_by_tier.fetch(tier.id)

        booking.booking_items.create!(
          ticket_tier: tier,
          tier_name: tier.name,
          quantity: quantity,
          unit_price_cents: tier.price_cents
        )

        next unless free_booking

        quantity.times do
          booking.tickets.create!(ticket_tier: tier)
        end

        tier.update!(tickets_sold: tier.tickets_sold + quantity)
      end

      booking
    end
  end

  def apply_stripe_session!(session)
    event.with_lock do
      lock!

      unless session.livemode == false &&
            session.id == stripe_checkout_session_id &&
            session.client_reference_id == id.to_s &&
            session.amount_total == total_cents &&
            session.currency == currency
        raise InvalidRequest, "Stripe checkout does not match this booking"
      end

      return if confirmed? || cancelled? || expired?

      if session.status == "complete" && session.payment_status == "paid"
        items = booking_items.order(:ticket_tier_id).to_a

        if items.empty? || items.sum(&:subtotal_cents) != total_cents
          raise InvalidRequest, "The booking items do not match its total"
        end

        tiers = event.ticket_tiers
                    .where(id: items.map(&:ticket_tier_id))
                    .order(:id)
                    .lock
                    .index_by(&:id)

        items.each do |item|
          tier = tiers.fetch(item.ticket_tier_id)

          if tier.seats_left.negative?
            raise Unavailable, "Reserved inventory is inconsistent"
          end

          item.quantity.times do
            tickets.create!(ticket_tier: tier)
          end

          tier.update!(
            tickets_sold: tier.tickets_sold + item.quantity
          )
        end

        update!(
          status: :confirmed,
          confirmed_at: Time.current,
          stripe_payment_intent_id: session.payment_intent
        )

        # If this booking originated from a waitlist reservation, mark it converted
        WaitlistEntry.find_by(booking_id: id, status: :notified)
                     &.update!(status: :converted)
      elsif session.status == "expired"
        update!(status: :expired)
      else
        raise InvalidRequest, "Stripe checkout is not paid or expired"
      end
    end
  end


  private

  # When a waitlist-originated booking expires or is cancelled without payment,
  # abandon the waitlist entry and re-trigger promotion for the next person.
  def broadcast_tier_seat_updates
    booking_items.includes(:ticket_tier).each do |item|
      item.ticket_tier.broadcast_seat_update
    rescue StandardError => e
      Rails.logger.warn("broadcast_tier_seat_updates failed: #{e.message}")
    end
  end

  def handle_waitlist_on_status_change
    return unless expired? || cancelled?

    # Broadcast seat count update for pre-payment cancels (reserved_quantity drops)
    booking_items.includes(:ticket_tier).each do |item|
      item.ticket_tier.broadcast_seat_update
    end

    entry = WaitlistEntry.find_by(booking_id: id, status: :notified)
    return unless entry

    entry.update!(status: :abandoned)

    # Re-promote next person in queue for each affected tier
    booking_items.includes(:ticket_tier).each do |item|
      WaitlistNotifier.call(item.ticket_tier)
    end
  end
end
