require "rails_helper"

RSpec.describe "Ticket cancellation", type: :request do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee)  { create(:user) }
  let(:event)     { create(:event, status: :approved, organizer: organizer, starts_at: 1.week.from_now) }
  let(:tier)      { create(:ticket_tier, event: event, capacity: 10, tickets_sold: 0, price_cents: 0) }

  let(:booking) do
    Booking.create!(
      user:         attendee,
      event:        event,
      status:       :confirmed,
      total_cents:  0,
      currency:     "usd",
      confirmed_at: Time.current
    )
  end

  let(:ticket) do
    t = booking.tickets.create!(ticket_tier: tier)
    tier.update!(tickets_sold: 1)
    booking.booking_items.create!(
      ticket_tier:      tier,
      tier_name:        tier.name,
      quantity:         1,
      unit_price_cents: 0
    )
    t
  end

  def log_in(user)
    post "/login", params: { email: user.email, password: "Password123!" }
  end

  it "requires login" do
    ticket
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(login_path)
    expect(ticket.reload.cancelled_at).to be_nil
  end

  it "returns 404 for another user's ticket" do
    ticket
    other = create(:user)
    log_in(other)
    delete cancel_ticket_path(ticket)
    expect(response).to have_http_status(:not_found)
    expect(ticket.reload.cancelled_at).to be_nil
  end

  it "cancels the ticket and redirects to my tickets" do
    ticket
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(my_tickets_path)
    expect(ticket.reload.cancelled_at).not_to be_nil
  end

  it "decrements tickets_sold on successful cancel" do
    ticket
    log_in(attendee)
    expect { delete cancel_ticket_path(ticket) }
      .to change { tier.reload.tickets_sold }.by(-1)
  end

  it "rejects cancellation of an already cancelled ticket" do
    ticket.update!(cancelled_at: Time.current)
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(my_tickets_path)
    expect(flash[:alert]).to match(/already been cancelled/)
  end

  it "rejects cancellation of a checked-in ticket" do
    ticket.update!(checked_in_at: Time.current)
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(my_tickets_path)
    expect(flash[:alert]).to match(/already been used/)
  end

  it "rejects cancellation when event has started" do
    event.update_column(:starts_at, 1.hour.ago)
    ticket
    log_in(attendee)
    delete cancel_ticket_path(ticket)
    expect(response).to redirect_to(my_tickets_path)
    expect(flash[:alert]).to match(/already started/)
  end
end
