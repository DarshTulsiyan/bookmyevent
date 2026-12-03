require "rails_helper"

# Preliminary tests written before implementation.
# These define the expected behaviour of ticket cancellation
# and serve as a guide for the feature build.

RSpec.describe "Ticket cancellation (preliminary)", type: :request do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee)  { create(:user) }
  let(:event)     { create(:event, status: :approved, organizer: organizer, starts_at: 1.week.from_now) }
  let(:tier)      { create(:ticket_tier, event: event, capacity: 5, tickets_sold: 0, price_cents: 0) }

  let(:booking) do
    Booking.create!(
      user: attendee, event: event,
      status: :confirmed, total_cents: 0,
      currency: "usd", confirmed_at: Time.current
    )
  end

  let(:ticket) do
    t = booking.tickets.create!(ticket_tier: tier)
    tier.update!(tickets_sold: 1)
    booking.booking_items.create!(
      ticket_tier: tier, tier_name: tier.name,
      quantity: 1, unit_price_cents: 0
    )
    t
  end

  def log_in(user)
    post "/login", params: { email: user.email, password: "Password123!" }
  end

  it "a cancelled ticket is marked with cancelled_at" do
    ticket
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(ticket.reload.cancelled_at).not_to be_nil
  end

  it "cancelling a ticket releases the seat" do
    ticket
    log_in(attendee)
    expect { delete cancel_ticket_path(ticket) }
      .to change { tier.reload.tickets_sold }.by(-1)
  end

  it "a checked-in ticket cannot be cancelled" do
    ticket.update!(checked_in_at: Time.current)
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(ticket.reload.cancelled_at).to be_nil
  end

  it "requires the attendee to be logged in" do
    ticket
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(login_path)
  end
end
