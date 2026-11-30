class StripeWebhooksController < ActionController::API
  SUPPORTED_EVENTS = %w[
    checkout.session.completed
    checkout.session.expired
  ].freeze

  def create
    stripe_event = Stripe::Webhook.construct_event(
      request.raw_post,
      request.headers["Stripe-Signature"],
      ENV.fetch("STRIPE_WEBHOOK_SECRET")
    )

    return head :bad_request if stripe_event.livemode
    return head :ok unless SUPPORTED_EVENTS.include?(stripe_event.type)

    session = stripe_event.data.object
    booking_id = session.client_reference_id.to_s

    # Other sandbox checkouts may belong to a different application.
    return head :ok unless booking_id.match?(/\A[0-9]+\z/)

    booking = Booking.find_by(id: booking_id)
    return head :ok unless booking

    receipt = StripeWebhookEvent.create_or_find_by!(
      stripe_event_id: stripe_event.id
    ) do |record|
      record.event_type = stripe_event.type
    end

    receipt.with_lock do
      unless receipt.processed_at?
        booking.apply_stripe_session!(session)
        receipt.update!(processed_at: Time.current)
      end
    end

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  rescue Booking::InvalidRequest, Booking::Unavailable => error
    Rails.logger.error(
      "Stripe webhook processing failed: #{error.class}: #{error.message}"
    )
    head :unprocessable_content
  end
end
