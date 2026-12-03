# Promotes the next waiting user when a seat opens on a tier.
#
# Free tiers  → auto-confirm immediately (no payment needed).
# Paid tiers  → create a pending_payment booking (35-min hold) and log
#               that the user should be notified (live notifications deferred).
#
class WaitlistNotifier
  def self.call(tier)
    new(tier).call
  end

  def initialize(tier)
    @tier = tier
  end

  def call
    entry = WaitlistEntry.waiting_fifo.find_by(ticket_tier: @tier)
    return unless entry

    if @tier.price_cents.zero?
      promote_free!(entry)
    else
      promote_paid!(entry)
    end
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    Rails.logger.error("WaitlistNotifier failed tier_id=#{@tier.id}: #{e.message}")
  end

  private

  # --- Free tier: auto-confirm, ticket issued immediately ---

  def promote_free!(entry)
    user  = entry.user
    event = @tier.event

    ActiveRecord::Base.transaction do
      @tier.lock!
      return unless @tier.seats_left > 0

      booking = Booking.create!(
        user:         user,
        event:        event,
        status:       :confirmed,
        total_cents:  0,
        currency:     "usd",
        confirmed_at: Time.current
      )

      booking.booking_items.create!(
        ticket_tier:      @tier,
        tier_name:        @tier.name,
        quantity:         1,
        unit_price_cents: 0
      )

      booking.tickets.create!(ticket_tier: @tier)
      @tier.update!(tickets_sold: @tier.tickets_sold + 1)

      entry.update!(status: :converted, booking: booking)
    end

    # TODO: notify user via live toast when live updates are implemented
    Rails.logger.info("WaitlistNotifier: free ticket created for user_id=#{user.id} event_id=#{event.id}")
  end

  # --- Paid tier: reserve with pending_payment, user must checkout ---

  def promote_paid!(entry)
    user  = entry.user
    event = @tier.event
    booking = nil

    ActiveRecord::Base.transaction do
      @tier.lock!
      return unless @tier.seats_left > 0

      booking = Booking.create!(
        user:         user,
        event:        event,
        status:       :pending_payment,
        total_cents:  @tier.price_cents,
        currency:     "usd",
        expires_at:   35.minutes.from_now
      )

      booking.booking_items.create!(
        ticket_tier:      @tier,
        tier_name:        @tier.name,
        quantity:         1,
        unit_price_cents: @tier.price_cents
      )

      # No ticket yet — created by apply_stripe_session! after webhook confirms
      # No tickets_sold increment yet — happens after payment confirmed

      entry.update!(status: :notified, booking: booking)
    end

    # TODO: notify user via live toast when live updates are implemented
    Rails.logger.info("WaitlistNotifier: seat reserved for user_id=#{user.id} booking_id=#{booking&.id}")
  end
end
