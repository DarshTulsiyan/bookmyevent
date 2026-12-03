require "rails_helper"

RSpec.describe WaitlistEntry, type: :model do
  let(:user)  { create(:user) }
  let(:event) { create(:event, status: :approved, starts_at: 1.week.from_now) }
  let(:tier)  { create(:ticket_tier, event: event) }

  it "is valid with waiting status" do
    entry = WaitlistEntry.new(user: user, event: event, ticket_tier: tier, status: :waiting)
    expect(entry).to be_valid
  end

  it "prevents a user from joining the same tier twice" do
    WaitlistEntry.create!(user: user, event: event, ticket_tier: tier, status: :waiting)
    duplicate = WaitlistEntry.new(user: user, event: event, ticket_tier: tier, status: :waiting)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:user_id]).to be_present
  end

  it "allows a user to rejoin after abandoning" do
    WaitlistEntry.create!(user: user, event: event, ticket_tier: tier, status: :abandoned)
    new_entry = WaitlistEntry.new(user: user, event: event, ticket_tier: tier, status: :waiting)
    expect(new_entry).to be_valid
  end

  it "validates tier belongs to the event" do
    other_event = create(:event, status: :approved)
    other_tier  = create(:ticket_tier, event: other_event)
    entry = WaitlistEntry.new(user: user, event: event, ticket_tier: other_tier)
    expect(entry).not_to be_valid
    expect(entry.errors[:ticket_tier]).to be_present
  end

  describe ".waiting_fifo" do
    it "returns waiting entries ordered by created_at ascending" do
      e1 = WaitlistEntry.create!(user: user, event: event, ticket_tier: tier, status: :waiting, created_at: 2.hours.ago)
      user2 = create(:user)
      e2 = WaitlistEntry.create!(user: user2, event: event, ticket_tier: tier, status: :waiting, created_at: 1.hour.ago)

      expect(WaitlistEntry.waiting_fifo.to_a).to eq([ e1, e2 ])
    end

    it "excludes non-waiting entries" do
      WaitlistEntry.create!(user: user, event: event, ticket_tier: tier, status: :converted)
      expect(WaitlistEntry.waiting_fifo).to be_empty
    end
  end
end
