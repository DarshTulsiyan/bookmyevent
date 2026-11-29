require "rails_helper"

RSpec.describe Event, type: :model do

describe "editing reviewed ticket prices" do
  %i[draft rejected].each do |event_status|
    it "allows tier editing for #{event_status} events" do
      event = FactoryBot.build(:event, status: event_status)

      expect(event.ticket_tiers_editable?).to be(true)
    end

    it "does not withdraw a #{event_status} event" do
      event = FactoryBot.create(:event, status: event_status)

      expect(event.withdraw_for_editing).to be(false)
      expect(event.reload.status).to eq(event_status.to_s)
    end
  end

  %i[pending approved].each do |event_status|
    it "locks tiers until an #{event_status} event is withdrawn" do
      event = FactoryBot.create(:event, status: event_status)

      expect(event.ticket_tiers_editable?).to be(false)
      expect(event.withdrawable_for_editing?).to be(true)

      expect(event.withdraw_for_editing).to be(true)
      expect(event.reload).to be_draft
      expect(event.ticket_tiers_editable?).to be(true)
    end
  end

  it "blocks withdrawal when sold inventory is recorded" do
    event = FactoryBot.create(:event, status: :approved)

    FactoryBot.create(
      :ticket_tier,
      event: event,
      capacity: 10,
      tickets_sold: 1
    )

    expect(event.withdrawable_for_editing?).to be(false)
    expect(event.withdraw_for_editing).to be(false)
    expect(event.reload).to be_approved
  end
end

  it "accepts valid event details" do
    expect(FactoryBot.build(:event)).to be_valid
  end

  it "requires an organizer" do
    expect(FactoryBot.build(:event, organizer: nil)).not_to be_valid
  end

  it "requires a title" do
    expect(FactoryBot.build(:event, title: "")).not_to be_valid
  end

  it "requires a venue" do
    expect(FactoryBot.build(:event, venue: "")).not_to be_valid
  end

  it "requires a start time" do
    expect(FactoryBot.build(:event, starts_at: nil)).not_to be_valid
  end

  it "requires a total capacity" do
    expect(FactoryBot.build(:event, total_capacity: nil)).not_to be_valid
  end

  it "requires a total capacity greater than zero" do
    expect(FactoryBot.build(:event, total_capacity: 0)).not_to be_valid
    expect(FactoryBot.build(:event, total_capacity: -5)).not_to be_valid
  end

  it "requires a whole-number total capacity" do
    expect(FactoryBot.build(:event, total_capacity: 2.5)).not_to be_valid
  end

  it "is pending when created" do
    expect(Event.new).to be_draft
  end

  describe ".publicly_visible" do
    it "returns approved future events soonest first and excludes other events" do
      later = FactoryBot.create(:event, status: :approved, starts_at: 2.days.from_now)
      soonest = FactoryBot.create(:event, status: :approved, starts_at: 1.day.from_now)
      FactoryBot.create(:event, status: :pending, starts_at: 3.days.from_now)
      FactoryBot.create(:event, status: :rejected, starts_at: 4.days.from_now)
      past = FactoryBot.create(:event, status: :approved)
      past.update_column(:starts_at, 1.day.ago)

      expect(Event.publicly_visible).to eq([ soonest, later ])
    end
  end

  it "rejects a start time in the past" do
    event = FactoryBot.build(:event, starts_at: 1.day.ago)

    expect(event).not_to be_valid
    expect(event.errors[:starts_at]).to include("must be in the future")
  end

  it "allows editing other details after the event has started" do
    event = FactoryBot.create(:event)
    event.update_column(:starts_at, 1.day.ago)

    expect(event.update(title: "Renamed")).to be(true)
  end

  it "rejects an unknown status" do
    expect(FactoryBot.build(:event, status: "archived")).not_to be_valid
  end

  describe "ticket tier capacity validation" do
    let(:organizer) { FactoryBot.create(:user, :organizer) }

    let(:event) do
      FactoryBot.create(
        :event,
        organizer: organizer,
        total_capacity: 100
      )
    end

    it "allows combined tier capacity equal to event capacity" do
      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "General",
        capacity: 60
      )

      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "VIP",
        capacity: 40
      )

      expect(event.reload).to be_valid
    end

    it "rejects combined tier capacity exceeding event capacity" do
      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "General",
        capacity: 60
      )

      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "VIP",
        capacity: 40
      )

      event.total_capacity = 99

      expect(event).not_to be_valid
      expect(event.errors[:total_capacity]).to include(
        "cannot be less than the combined ticket tier capacities"
      )
    end
  end

  describe "#seats_left" do
    let(:organizer) { FactoryBot.create(:user, :organizer) }

    let(:event) do
      FactoryBot.create(
        :event,
        organizer: organizer,
        total_capacity: 100
      )
    end

    it "returns the total remaining seats across all ticket tiers" do
      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "General",
        capacity: 60,
        tickets_sold: 20
      )

      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "VIP",
        capacity: 40,
        tickets_sold: 10
      )

      expect(event.seats_left).to eq(70)
    end

    it "returns zero when no seats remain" do
      FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "General",
        capacity: 100,
        tickets_sold: 100
      )

      expect(event.seats_left).to eq(0)
    end

    it "returns zero when the event has no ticket tiers" do
      expect(event.seats_left).to eq(0)
    end
  end

  describe "approval decisions" do
    it "approves a pending event" do
      event = FactoryBot.create(:event, status: :pending)

      event.authorization_document.attach(io: StringIO.new("%PDF-1.4"), filename: "permit.pdf")
      expect(event.approve).to be(true)
      expect(event.reload).to be_approved
    end

    it "rejects a pending event" do
      event = FactoryBot.create(:event, status: :pending)

      expect(event.reject(reason: "Permit expired")).to be(true)
      expect(event.reload).to be_rejected
    end

    %i[approved rejected].each do |initial_status|
      %i[approve reject].each do |action|
        it "does not #{action} an #{initial_status} event" do
          event = FactoryBot.create(:event, status: initial_status)

          result = action == :reject ? event.reject(reason: "Permit expired") : event.approve
          expect(result).to be(false)
          expect(event.errors[:status]).to include(
            "can only be changed while pending"
          )
          expect(event.reload.status).to eq(initial_status.to_s)
        end
      end
    end
  end
end
