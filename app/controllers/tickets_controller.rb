class TicketsController < ApplicationController
  include CheckoutRedirect

  before_action :attendee_only

  def index
    @bookings = current_user.bookings
                            .confirmed
                            .includes(:event, tickets: :ticket_tier)
                            .order(created_at: :desc, id: :desc)

    @pending_bookings = current_user.bookings
                                    .pending_payment
                                    .includes(:event)
                                    .order(created_at: :desc, id: :desc)
  end

  # One ticket's QR code as an SVG image, loaded only when the attendee opens
  # it. Limited to the current user's own confirmed bookings; never cached,
  # because the QR is the admission credential.
  def qr
    ticket = Ticket.joins(:booking)
                   .merge(current_user.bookings.confirmed)
                   .find_by(id: params[:id])
    return head :not_found unless ticket

    response.headers["Cache-Control"] = "private, no-store"
    send_data helpers.ticket_qr_svg(ticket),
              type: "image/svg+xml",
              disposition: "inline"
  end

  def create
    ticket_tier = TicketTier.includes(:event).find_by(
      id: params[:ticket_tier_id]
    )
    return head :not_found unless ticket_tier

    booking = Booking.reserve!(
      user: current_user,
      event: ticket_tier.event,
      tickets_by_tier: { ticket_tier.id => 1 }
    )

    redirect_booking_to_checkout(booking)
  rescue Booking::InvalidRequest, Booking::Unavailable => error
    redirect_to event_path(ticket_tier.event),
                alert: error.message,
                status: :see_other
  rescue ActiveRecord::RecordInvalid
    redirect_to event_path(ticket_tier.event),
                alert: "Booking could not be completed. Please try again.",
                status: :see_other
  end
end
