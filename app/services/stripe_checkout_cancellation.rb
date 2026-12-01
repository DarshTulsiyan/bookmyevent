
class StripeCheckoutCancellation
  class CancellationError < StandardError; end

  def initialize(booking, sessions: nil)
    @booking = booking
    @sessions = sessions
  end

  def call
    @booking.event.with_lock do
      @booking.with_lock do
        unless @booking.pending_payment?
          raise CancellationError,
                "This booking cannot be cancelled"
        end

        if @booking.stripe_checkout_session_id.present?
          session = sessions.retrieve(
            @booking.stripe_checkout_session_id
          )

          case session.status
          when "open"
            session = sessions.expire(session.id)
          when "expired"
            # Stripe has already expired the session.
          when "complete"
            raise CancellationError,
                  "Payment has already been completed"
          else
            raise CancellationError,
                  "Unable to cancel this checkout"
          end

          unless session.status == "expired"
            raise CancellationError,
                  "Stripe checkout could not be expired"
          end
        end

        @booking.update!(status: :cancelled)
      end
    end

    @booking
  end

  private

  def sessions
    @sessions ||= begin
      key = ENV.fetch("STRIPE_SECRET_KEY")

      unless key.start_with?("sk_test_")
        raise CancellationError,
              "A Stripe sandbox secret key is required"
      end

      client = Stripe::StripeClient.new(key)
      client.v1.checkout.sessions
    end
  rescue KeyError
    raise CancellationError,
          "Stripe sandbox configuration is missing"
  end
end
