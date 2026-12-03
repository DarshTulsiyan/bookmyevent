require "rails_helper"

RSpec.describe EventsHelper, type: :helper do
  it "summarizes a draft without allocated capacity" do
    event = FactoryBot.build(:event, status: :draft)

    expect(helper.tier_summary(event)).to include(allocation_percent: 0, allocated: 0)
  end

  it "distinguishes tickets not on sale, sold out, low availability, and on sale" do
    expect(helper.availability_chip(0, 0)).to include("Tickets soon")
    expect(helper.availability_chip(0, 10)).to include("Sold out")
    expect(helper.availability_chip(2, 10)).to include("Almost gone")
    expect(helper.availability_chip(8, 10)).to include("On sale")
  end

  it "labels an event that has already started" do
    event = FactoryBot.build(:event, starts_at: 1.minute.ago)
    expect(helper.relative_start(event)).to eq("Happening now")
  end
end

RSpec.describe CheckInsHelper, type: :helper do
  let(:booking) { instance_double("Booking", confirmed?: true, event_id: 1) }
  let(:tier)    { instance_double("TicketTier", event_id: 1, name: "General") }

  def build_ticket(cancelled_at: nil, checked_in_at: nil)
    instance_double("Ticket",
      cancelled_at: cancelled_at,
      cancelled?:   cancelled_at.present?,
      checked_in?:  checked_in_at.present?,
      booking:      booking)
  end

  it "shows Cancelled badge for a cancelled ticket" do
    ticket = build_ticket(cancelled_at: Time.current)
    expect(helper.check_in_status_badge(ticket)).to include("Cancelled")
  end

  it "shows Checked In badge for a checked-in ticket" do
    ticket = build_ticket(checked_in_at: Time.current)
    expect(helper.check_in_status_badge(ticket)).to include("Checked In")
  end

  it "shows Not valid badge when booking is not confirmed" do
    allow(booking).to receive(:confirmed?).and_return(false)
    ticket = build_ticket
    expect(helper.check_in_status_badge(ticket)).to include("Not valid")
  end

  it "shows Not Checked In badge for an active ticket" do
    ticket = build_ticket
    expect(helper.check_in_status_badge(ticket)).to include("Not Checked In")
  end

  it "returns Cancelled label for a cancelled ticket" do
    ticket = build_ticket(cancelled_at: Time.current)
    expect(helper.check_in_status_label(ticket)).to eq("Cancelled")
  end

  it "returns Checked In label for a checked-in ticket" do
    ticket = build_ticket(checked_in_at: Time.current)
    expect(helper.check_in_status_label(ticket)).to eq("Checked In")
  end

  it "returns Not Checked In label for an active ticket" do
    ticket = build_ticket
    expect(helper.check_in_status_label(ticket)).to eq("Not Checked In")
  end
end

RSpec.describe ApplicationHelper, type: :helper do
  it "renders a navigation link without an optional icon" do
    allow(helper).to receive(:current_page?).and_return(false)
    expect(helper.nav_link("Events", events_path)).to include("Events")
    expect(helper.nav_link("Events", events_path)).not_to include("<svg")
  end
end
