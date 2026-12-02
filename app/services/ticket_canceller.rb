# Cancels one ticket, issues a partial Stripe refund if paid, releases the
# seat, and triggers waitlist promotion. All DB mutations run inside the
# ticket's row lock so concurrent cancel attempts on the same ticket are safe.
#
#   result = TicketCanceller.new(ticket).call
#   # => true on success
#   # raises NotCancellable or RefundFailed on failure
#
class TicketCanceller
  class NotCancellable < StandardError; end
  class RefundFailed   < StandardError; end

  def initialize(ticket)
    @ticket = ticket
  end

  def call
    tier_to_notify = nil

    # Lock order: ticket → booking → tier. Always the same order to prevent
    # deadlocks when two requests cancel different tickets on the same booking.
    @ticket.with_lock do
      raise NotCancellable, "This ticket has already been cancelled" if @ticket.cancelled?
      raise NotCancellable, "This ticket has already been used for entry" if @ticket.checked_in?

      booking = @ticket.booking
      booking.lock!

      raise NotCancellable, "This booking is not active" unless booking.confirmed?
      raise NotCancellable, "The event has already started — tickets cannot be cancelled" unless booking.event.starts_at.future?

      tier = @ticket.ticket_tier
      tier.lock!

      item = booking.booking_items.find_by!(ticket_tier_id: tier.id)
      price = item.unit_price_cents

      # Refund before any DB mutation — if Stripe fails nothing is changed.
      issue_stripe_refund!(booking, price) if paid?(booking, price)

      # --- DB mutations ---
      @ticket.update!(cancelled_at: Time.current)

      tier.update!(tickets_sold: tier.tickets_sold - 1)

      if item.quantity > 1
        item.update!(quantity: item.quantity - 1)
      else
        item.destroy!
      end

      booking.update!(total_cents: booking.total_cents - price)

      # Cancel the whole booking if no active tickets remain
      remaining = booking.active_tickets.where.not(id: @ticket.id).count
      if remaining.zero?
        booking.update!(status: :cancelled, cancelled_at: Time.current)
      end

      tier_to_notify = tier
    end

    # After the lock is released, notify the next person on the waitlist
    WaitlistNotifier.call(tier_to_notify) if tier_to_notify

    true
  end

  private

  def paid?(booking, price)
    price > 0 && booking.stripe_payment_intent_id.present?
  end

  def issue_stripe_refund!(booking, amount)
    key    = ENV.fetch("STRIPE_SECRET_KEY")
    client = Stripe::StripeClient.new(key)

    client.v1.refunds.create(
      {
        payment_intent: booking.stripe_payment_intent_id,
        amount:         amount
      },
      {
        idempotency_key: "refund-ticket-#{@ticket.id}"
      }
    )
  rescue Stripe::StripeError => e
    raise RefundFailed, "Refund could not be processed: #{e.message}"
  end
end
