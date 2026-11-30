class StripeCheckout
  class InvalidCheckout < StandardError; end

  def initialize(booking, sessions: nil, base_url: nil)
    @booking = booking
    @sessions = sessions
    @base_url = base_url
  end

  def call
    @booking.with_lock do
      unless @booking.pending_payment?
        raise InvalidCheckout, "This booking is not awaiting payment"
      end

      if @booking.stripe_checkout_session_id.present?
        return sessions.retrieve(@booking.stripe_checkout_session_id)
      end

      items = @booking.booking_items.order(:id).to_a

      if items.empty?
        raise InvalidCheckout, "This booking has no selected tickets"
      end

      unless items.sum(&:subtotal_cents) == @booking.total_cents
        raise InvalidCheckout, "The booking total does not match its tickets"
      end

      if @booking.expires_at < 30.minutes.from_now
        raise InvalidCheckout, "This checkout could not be started in time"
      end

      session = sessions.create(
        {
          mode: "payment",
          allowed_payment_method_types: [ "card" ],
          client_reference_id: @booking.id.to_s,
          metadata: {
            booking_id: @booking.id.to_s
          },
          line_items: items.map do |item|
            {
              price_data: {
                currency: @booking.currency,
                unit_amount: item.unit_price_cents,
                product_data: {
                  name: item.tier_name
                }
              },
              quantity: item.quantity
            }
          end,
          expires_at: @booking.expires_at.to_i,
          success_url: "#{base_url}/bookings/#{@booking.id}",
          cancel_url: "#{base_url}/bookings/#{@booking.id}"
        },
        {
          idempotency_key: "booking-checkout-#{@booking.id}"
        }
      )

      if session.livemode
        raise InvalidCheckout, "Only Stripe Sandbox checkout is supported"
      end

      @booking.update!(
        stripe_checkout_session_id: session.id,
        expires_at: Time.at(session.expires_at).utc
      )

      session
    end
  end

  private

  def sessions
    @sessions ||= begin
      key = ENV.fetch("STRIPE_SECRET_KEY")

      unless key.start_with?("sk_test_")
        raise InvalidCheckout, "A Stripe sandbox secret key is required"
      end

      client = Stripe::StripeClient.new(key)
      client.v1.checkout.sessions
    end
  end

  def base_url
    @base_url ||= ENV.fetch("APP_BASE_URL").delete_suffix("/")
  end
end
