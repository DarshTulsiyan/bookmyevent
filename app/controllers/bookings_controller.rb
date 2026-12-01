class BookingsController < ApplicationController
  include CheckoutRedirect

  before_action :attendee_only
  before_action :set_booking, only: %i[show checkout cancel]

  def create
    @event = Event.find_by(id: params[:event_id])
    return head :not_found unless @event

    booking = Booking.reserve!(
      user: current_user,
      event: @event,
      tickets_by_tier: selected_tickets_by_tier
    )

    redirect_booking_to_checkout(booking)
  rescue Booking::InvalidRequest, Booking::Unavailable => error
    redirect_to event_path(@event),
                alert: error.message,
                status: :see_other
  rescue ActiveRecord::RecordInvalid
    redirect_to event_path(@event),
                alert: "Booking could not be completed. Please try again.",
                status: :see_other
  end

  def show
    @items = @booking.booking_items.order(:id)
  end

  def checkout
    redirect_booking_to_checkout(@booking)
  end


def cancel
  StripeCheckoutCancellation.new(@booking).call

  redirect_to booking_path(@booking),
              notice: "Your checkout has been cancelled. Reserved seats are now available again.",
              status: :see_other
rescue StripeCheckoutCancellation::CancellationError => error
  redirect_to booking_path(@booking),
              alert: error.message,
              status: :see_other
rescue Stripe::StripeError => error
  Rails.logger.error(
    "Stripe cancellation failed booking_id=#{@booking.id}: #{error.message}"
  )

  redirect_to booking_path(@booking),
              alert: "Checkout could not be cancelled. Please try again.",
              status: :see_other
end


  private

  def set_booking
    @booking = current_user.bookings.find_by(id: params[:id])
    head :not_found unless @booking
  end

  def selected_tickets_by_tier
    quantities = params[:tickets_by_tier]

    unless quantities.is_a?(ActionController::Parameters)
      raise Booking::InvalidRequest, "Select at least one ticket tier"
    end

    quantities.each_pair.with_object({}) do |(id, quantity), selected|
      next if quantity.to_s.blank? || quantity.to_s == "0"

      tier_id = Integer(id.to_s, 10)
      ticket_count = Integer(quantity.to_s, 10)

      if selected.key?(tier_id)
        raise Booking::InvalidRequest, "Select each ticket tier only once"
      end

      selected[tier_id] = ticket_count
    end
  rescue ArgumentError, TypeError
    raise Booking::InvalidRequest, "Ticket quantities must be whole numbers"
  end
end
