require "rails_helper"

RSpec.describe "Stripe checkout flow", type: :request do
  let(:attendee) { FactoryBot.create(:user) }
  let(:event) { FactoryBot.create(:event, status: :approved) }

  let!(:tier) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "General",
      capacity: 5,
      price: "12.50"
    )
  end

  let(:session) do
    Stripe::Checkout::Session.construct_from(
      id: "cs_test_flow",
      status: "open",
      url: "https://checkout.stripe.com/test-flow"
    )
  end

  before do
    post login_path, params: {
      email: attendee.email,
      password: "Password123!"
    }
  end

  def stub_checkout
    service = instance_double(StripeCheckout, call: session)
    allow(StripeCheckout).to receive(:new).and_return(service)
  end

  it "redirects a multi-ticket booking to Stripe without issuing tickets" do
    stub_checkout

    expect {
      post bookings_path, params: {
        event_id: event.id,
        tickets_by_tier: { tier.id.to_s => "2" }
      }
    }.not_to change(Ticket, :count)

    expect(response).to redirect_to(session.url)

    booking = attendee.bookings.last
    expect(booking).to be_pending_payment
    expect(booking.total_cents).to eq(2500)
    expect(tier.reload.seats_left).to eq(3)
  end

  it "redirects the single-ticket button to Stripe" do
    stub_checkout

    post tickets_path, params: {
      ticket_tier_id: tier.id
    }

    expect(response).to redirect_to(session.url)
    expect(attendee.bookings.last.total_cents).to eq(1250)
    expect(attendee.tickets.count).to eq(0)
  end

  it "shows the owner's checkout summary" do
    booking = Booking.reserve!(
      user: attendee,
      event: event,
      tickets_by_tier: { tier.id => 2 }
    )

    get booking_path(booking)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(
      "General",
      "$25.00",
      "Continue to payment"
    )
  end

  it "prevents access to another attendee's booking" do
    booking = Booking.reserve!(
      user: FactoryBot.create(:user),
      event: event,
      tickets_by_tier: { tier.id => 1 }
    )

    get booking_path(booking)
    expect(response).to have_http_status(:not_found)

    post checkout_booking_path(booking)
    expect(response).to have_http_status(:not_found)
  end

  it "offers a retry when Stripe is unavailable" do
    service = instance_double(StripeCheckout)

    allow(StripeCheckout).to receive(:new).and_return(service)
    allow(service).to receive(:call)
      .and_raise(Stripe::APIConnectionError.new("Unavailable"))

    post bookings_path, params: {
      event_id: event.id,
      tickets_by_tier: { tier.id.to_s => "1" }
    }

    booking = attendee.bookings.last

    expect(response).to redirect_to(booking_path(booking))
    expect(booking).to be_pending_payment
    expect(booking.tickets.count).to eq(0)
  end

  it "does not treat a forged success query parameter as payment" do
    booking = Booking.reserve!(
      user: attendee,
      event: event,
      tickets_by_tier: { tier.id => 1 }
    )

    get booking_path(booking), params: { success: "true" }

    expect(response).to have_http_status(:ok)
    expect(booking.reload).to be_pending_payment
    expect(booking.tickets.count).to eq(0)
  end
end
