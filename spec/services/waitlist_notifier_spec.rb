require "rails_helper"

RSpec.describe WaitlistNotifier do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee)  { create(:user) }
  let(:waiter)    { create(:user) }
  let(:event)     { create(:event, status: :approved, organizer: organizer, starts_at: 1.week.from_now) }

  describe "#call — free tier" do
    let(:tier) { create(:ticket_tier, event: event, capacity: 2, tickets_sold: 1, price_cents: 0) }

    let!(:entry) do
      WaitlistEntry.create!(user: waiter, event: event, ticket_tier: tier, status: :waiting)
    end

    it "creates a confirmed booking and ticket for the waiting user" do
      expect { WaitlistNotifier.call(tier) }
        .to change { waiter.bookings.confirmed.count }.by(1)
        .and change { waiter.tickets.count }.by(1)
    end

    it "increments tickets_sold on the tier" do
      expect { WaitlistNotifier.call(tier) }
        .to change { tier.reload.tickets_sold }.by(1)
    end

    it "marks the waitlist entry as converted" do
      WaitlistNotifier.call(tier)
      expect(entry.reload).to be_converted
    end

    it "does nothing when no seats are available" do
      tier.update!(tickets_sold: tier.capacity)
      expect { WaitlistNotifier.call(tier) }
        .not_to change { waiter.tickets.count }
    end

    it "does nothing when no one is waiting" do
      entry.update!(status: :abandoned)
      expect { WaitlistNotifier.call(tier) }
        .not_to change { Booking.count }
    end
  end

  describe "#call — paid tier" do
    let(:tier) { create(:ticket_tier, event: event, capacity: 2, tickets_sold: 1, price_cents: 1000) }

    let!(:entry) do
      WaitlistEntry.create!(user: waiter, event: event, ticket_tier: tier, status: :waiting)
    end

    it "creates a pending_payment booking without a ticket" do
      expect { WaitlistNotifier.call(tier) }
        .to change { waiter.bookings.pending_payment.count }.by(1)
        .and(change { waiter.tickets.count }.by(0))
    end

    it "sets the booking total to the tier price" do
      WaitlistNotifier.call(tier)
      booking = waiter.bookings.pending_payment.last
      expect(booking.total_cents).to eq(1000)
    end

    it "sets expires_at to 35 minutes from now" do
      WaitlistNotifier.call(tier)
      booking = waiter.bookings.pending_payment.last
      expect(booking.expires_at).to be_within(5.seconds).of(35.minutes.from_now)
    end

    it "marks the waitlist entry as notified and links the booking" do
      WaitlistNotifier.call(tier)
      expect(entry.reload).to be_notified
      expect(entry.booking).to be_present
    end

    it "does not increment tickets_sold (seat held via reserved_quantity)" do
      expect { WaitlistNotifier.call(tier) }
        .not_to change { tier.reload.tickets_sold }
    end
  end

  describe "FIFO ordering" do
    let(:tier) { create(:ticket_tier, event: event, capacity: 3, tickets_sold: 2, price_cents: 0) }
    let(:waiter2) { create(:user) }

    it "promotes the earliest waiting user first" do
      entry1 = WaitlistEntry.create!(user: waiter,  event: event, ticket_tier: tier, status: :waiting, created_at: 2.hours.ago)
      entry2 = WaitlistEntry.create!(user: waiter2, event: event, ticket_tier: tier, status: :waiting, created_at: 1.hour.ago)

      WaitlistNotifier.call(tier)

      expect(entry1.reload).to be_converted
      expect(entry2.reload).to be_waiting
    end
  end
end
