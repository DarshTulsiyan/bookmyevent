require "rails_helper"

RSpec.describe "Booking reservations", type: :model do
  let(:attendee) { FactoryBot.create(:user) }
  let(:event) { FactoryBot.create(:event, status: :approved) }

  let!(:general) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "General",
      capacity: 3,
      price: "12.50"
    )
  end

  def reserve(selection)
    Booking.reserve!(
      user: attendee,
      event: event,
      tickets_by_tier: selection
    )
  end

  it "reserves paid tickets without issuing them" do
    booking = reserve({ general.id => 2 })

    expect(booking).to be_pending_payment
    expect(booking.total_cents).to eq(2500)
    expect(booking.currency).to eq("usd")
    expect(booking.expires_at).to be_present
    expect(booking.tickets.count).to eq(0)

    item = booking.booking_items.first
    expect(item.quantity).to eq(2)
    expect(item.unit_price_cents).to eq(1250)
    expect(item.subtotal_cents).to eq(2500)

    expect(general.reload.tickets_sold).to eq(0)
    expect(general.reserved_quantity).to eq(2)
    expect(general.seats_left).to eq(1)
  end

  it "captures prices and tier names at reservation time" do
    booking = reserve({ general.id => 1 })

    general.update!(name: "Renamed", price: "99")

    item = booking.booking_items.reload.first
    expect(item.tier_name).to eq("General")
    expect(item.unit_price_cents).to eq(1250)
    expect(booking.reload.total_cents).to eq(1250)
  end

  it "calculates a total across multiple tiers" do
    vip = FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "VIP",
      capacity: 2,
      price: "25"
    )

    booking = reserve({ general.id => 2, vip.id => 1 })

    expect(booking.total_cents).to eq(5000)
    expect(booking.booking_items.count).to eq(2)
    expect(booking.tickets.count).to eq(0)
  end

  it "does not allow another attendee to reserve held seats" do
    reserve({ general.id => 3 })

    expect {
      Booking.reserve!(
        user: FactoryBot.create(:user),
        event: event,
        tickets_by_tier: { general.id => 1 }
      )
    }.to raise_error(Booking::Unavailable, "General: Sold Out")

    expect(event.bookings.count).to eq(1)
    expect(general.reload.seats_left).to eq(0)
  end

  it "creates no partial reservation when one tier is unavailable" do
    vip = FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "VIP",
      capacity: 1,
      price: "25"
    )

    expect {
      reserve({ general.id => 1, vip.id => 2 })
    }.to raise_error(Booking::Unavailable)

    expect(event.bookings.count).to eq(0)
    expect(BookingItem.count).to eq(0)
    expect(general.reload.seats_left).to eq(3)
  end

  it "confirms free bookings immediately" do
    general.update!(price: "0")

    booking = reserve({ general.id => 2 })

    expect(booking).to be_confirmed
    expect(booking.total_cents).to eq(0)
    expect(booking.confirmed_at).to be_present
    expect(booking.expires_at).to be_nil
    expect(booking.tickets.count).to eq(2)
    expect(general.reload.tickets_sold).to eq(2)
    expect(general.reserved_quantity).to eq(0)
    expect(general.seats_left).to eq(1)
  end

  it "rejects tiers belonging to another event" do
    other_tier = FactoryBot.create(:ticket_tier)

    expect {
      reserve({ other_tier.id => 1 })
    }.to raise_error(
      Booking::InvalidRequest,
      "Select ticket tiers belonging to this event"
    )

    expect(event.bookings.count).to eq(0)
  end

  it "rejects unapproved events" do
    event.update!(status: :draft)

    expect {
      reserve({ general.id => 1 })
    }.to raise_error(Booking::Unavailable, "Event not open")
  end

  it "rejects malformed selections" do
    [
      {},
      { general.id => 0 },
      { general.id => -1 },
      { general.id => 1.5 },
      { general.id.to_s => 1 }
    ].each do |selection|
      expect {
        reserve(selection)
      }.to raise_error(Booking::InvalidRequest)
    end

    expect(event.bookings.count).to eq(0)
  end
end
