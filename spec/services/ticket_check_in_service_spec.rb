require "rails_helper"

RSpec.describe TicketCheckInService do
  include ActiveSupport::Testing::TimeHelpers

  let(:organizer) { FactoryBot.create(:user, :organizer) }
  let(:event) { FactoryBot.create(:event, organizer: organizer, status: :approved) }
  let(:tier) { FactoryBot.create(:ticket_tier, event: event, name: "General Admission") }
  let(:alice) { FactoryBot.create(:user, name: "Alice Smith") }
  let(:booking) { FactoryBot.create(:booking, user: alice, event: event) }
  let!(:tickets) { Array.new(4) { FactoryBot.create(:ticket, booking: booking, ticket_tier: tier) } }

  def check_in(ticket, by: organizer, at: event)
    described_class.call(ticket: ticket, organizer: by, event: at)
  end

  it "checks in a valid ticket and records who and when" do
    freeze_time do
      result = check_in(tickets.first)

      expect(result.status).to eq(:checked_in)
      expect(result).to be_success
      expect(tickets.first.reload.checked_in_at).to eq(Time.current)
      expect(tickets.first.checked_in_by).to eq(organizer)
    end
  end

  it "checks in only the given ticket of a multi-ticket booking" do
    result = check_in(tickets[1])

    expect(result.status).to eq(:checked_in)
    expect(tickets.map { |ticket| ticket.reload.checked_in? }).to eq([ false, true, false, false ])
    expect(booking.reload).to be_confirmed
    expect(result.booking_attendance).to eq([ 1, 4 ])
  end

  it "counts booking attendance as tickets are admitted independently" do
    check_in(tickets[0])
    check_in(tickets[2])
    result = check_in(tickets[3])

    expect(result.booking_attendance).to eq([ 3, 4 ])
    expect(tickets[1].reload).not_to be_checked_in
  end

  it "rejects a repeated redemption and keeps the original time" do
    first = check_in(tickets.first)
    original = tickets.first.reload.checked_in_at

    travel 5.minutes do
      second = check_in(tickets.first)

      expect(second.status).to eq(:already_checked_in)
      expect(second).not_to be_success
      expect(second.checked_in_at).to eq(original)
    end

    expect(first).to be_success
    expect(tickets.first.reload.checked_in_at).to eq(original)
  end

  it "reports already checked in even when the caller holds a stale ticket" do
    stale = Ticket.find(tickets.first.id)
    check_in(tickets.first)

    expect(check_in(stale).status).to eq(:already_checked_in)
  end

  it "rejects a ticket for another event without disclosing it" do
    other_event = FactoryBot.create(:event, organizer: organizer, status: :approved)
    other_ticket = FactoryBot.create(:ticket, ticket_tier: FactoryBot.create(:ticket_tier, event: other_event))

    result = check_in(other_ticket)

    expect(result.status).to eq(:wrong_event)
    expect(result.ticket).to be_nil
    expect(other_ticket.reload).not_to be_checked_in
  end

  it "rejects an organizer who does not own the event" do
    intruder = FactoryBot.create(:user, :organizer)

    result = check_in(tickets.first, by: intruder)

    expect(result.status).to eq(:unauthorized)
    expect(result.ticket).to be_nil
    expect(tickets.first.reload).not_to be_checked_in
  end

  it "rejects attendees, suspended organizers and missing users" do
    suspended = organizer.tap { |user| user.update_columns(suspended: true) }

    expect(check_in(tickets.first, by: alice).status).to eq(:unauthorized)
    expect(check_in(tickets.first, by: suspended).status).to eq(:unauthorized)
    expect(check_in(tickets.first, by: nil).status).to eq(:unauthorized)
    expect(tickets.first.reload).not_to be_checked_in
  end

  it "rejects a missing ticket" do
    expect(check_in(nil).status).to eq(:invalid_ticket)
  end

  it "rejects tickets on a cancelled booking" do
    booking.update!(status: :cancelled)

    expect(check_in(tickets.first).status).to eq(:not_valid)
    expect(tickets.first.reload).not_to be_checked_in
  end

  it "rejects tickets when the event is not published" do
    event.update_columns(status: Event.statuses[:draft])

    expect(check_in(tickets.first).status).to eq(:not_valid)
  end

  it "does not write when the booking is cancelled between the checks and the update" do
    ticket = tickets.first
    ticket.booking # loaded as confirmed
    Booking.where(id: booking.id).update_all(status: "cancelled")

    result = check_in(ticket)

    expect(result.status).to eq(:not_valid)
    expect(ticket.reload).not_to be_checked_in
  end
end
