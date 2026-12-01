
class OrganizerController < ApplicationController
  before_action :organizer_only

  def dashboard
    @events = current_user.organized_events
                          .includes(:ticket_tiers)
                          .order(starts_at: :asc)

    event_ids = @events.pluck(:id)

    confirmed_items = BookingItem.joins(:booking)
                                 .where(
                                   bookings: {
                                     event_id: event_ids,
                                     status: :confirmed
                                   }
                                 )

    pending_items = BookingItem.joins(:booking)
                                .where(
                                  bookings: {
                                    event_id: event_ids,
                                    status: :pending_payment
                                  }
                                )

    @confirmed_revenue = confirmed_items.sum(
      "booking_items.quantity * booking_items.unit_price_cents"
    )

    @tickets_sold = confirmed_items.sum(:quantity)

    @reserved_seats = pending_items.sum(:quantity)

    @sales_by_tier = confirmed_items
                     .group(:ticket_tier_id)
                     .sum(:quantity)

    @revenue_by_tier = confirmed_items
                       .group(:ticket_tier_id)
                       .sum(
                         "booking_items.quantity * booking_items.unit_price_cents"
                       )

    @reserved_by_tier = pending_items
                        .group(:ticket_tier_id)
                        .sum(:quantity)
  end
end
