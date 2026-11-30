module CheckoutRedirect
  private

  def redirect_booking_to_checkout(booking)
    if booking.confirmed?
      return redirect_to my_tickets_path,
                         notice: "Booking ##{booking.id} confirmed. Your Ticket IDs are listed below.",
                         status: :see_other
    end

    session = StripeCheckout.new(booking).call

    unless session.status == "open" && session.url.present?
      return redirect_to booking_path(booking),
                         notice: "Checkout has finished. Refresh this page to see the latest payment status.",
                         status: :see_other
    end

    redirect_to session.url,
                allow_other_host: true,
                status: :see_other
  rescue Stripe::StripeError, StripeCheckout::InvalidCheckout => error
    Rails.logger.error(
      "Checkout unavailable booking_id=#{booking.id} error=#{error.class}"
    )

    redirect_to booking_path(booking),
                alert: "Checkout could not be opened. You can retry from this page.",
                status: :see_other
  end
end
