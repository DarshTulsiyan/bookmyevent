require "rails_helper"

RSpec.describe StripeCheckout do
  let(:attendee) { FactoryBot.create(:user) }
  let(:event) { FactoryBot.create(:event, status: :approved) }

  let(:tier) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "General",
      capacity: 5,
      price: "12.50"
    )
  end

  let(:booking) do
    Booking.reserve!(
      user: attendee,
      event: event,
      tickets_by_tier: { tier.id => 2 }
    )
  end

  let(:sessions) do
    instance_double(Stripe::Checkout::SessionService)
  end

  let(:session) do
    Stripe::Checkout::Session.construct_from(
      id: "cs_test_example",
      url: "https://checkout.stripe.com/test-example",
      livemode: false,
      expires_at: booking.expires_at.to_i
    )
  end

  def checkout
    described_class.new(
      booking,
      sessions: sessions,
      base_url: "http://localhost:3000"
    ).call
  end

  it "creates checkout using the stored ticket prices" do
    expect(sessions).to receive(:create).with(
      {
        mode: "payment",
        allowed_payment_method_types: [ "card" ],
        client_reference_id: booking.id.to_s,
        metadata: {
          booking_id: booking.id.to_s
        },
        line_items: [
          {
            price_data: {
              currency: "usd",
              unit_amount: 1250,
              product_data: {
                name: "General"
              }
            },
            quantity: 2
          }
        ],
        expires_at: booking.expires_at.to_i,
        success_url: "http://localhost:3000/bookings/#{booking.id}",
        cancel_url: "http://localhost:3000/bookings/#{booking.id}"
      },
      {
        idempotency_key: "booking-checkout-#{booking.id}"
      }
    ).and_return(session)

    expect(checkout.id).to eq("cs_test_example")

    expect(
      booking.reload.stripe_checkout_session_id
    ).to eq("cs_test_example")

    expect(booking).to be_pending_payment
    expect(booking.tickets.count).to eq(0)
  end

  it "reuses the existing Stripe session" do
    booking.update!(
      stripe_checkout_session_id: "cs_test_example"
    )

    expect(sessions).not_to receive(:create)

    expect(sessions).to receive(:retrieve)
      .with("cs_test_example")
      .and_return(session)

    expect(checkout.id).to eq("cs_test_example")
  end

  it "keeps the price captured before the tier was changed" do
    booking
    tier.update!(price: "99")

    expect(sessions).to receive(:create) do |params, _options|
      expect(
        params[:line_items].first[:price_data][:unit_amount]
      ).to eq(1250)

      session
    end

    checkout
  end

  it "rejects a booking that is already confirmed" do
    booking.update!(status: :confirmed)

    expect(sessions).not_to receive(:create)

    expect {
      checkout
    }.to raise_error(
      StripeCheckout::InvalidCheckout,
      "This booking is not awaiting payment"
    )
  end

  it "rejects inconsistent totals" do
    booking.update!(total_cents: 1)

    expect(sessions).not_to receive(:create)

    expect {
      checkout
    }.to raise_error(
      StripeCheckout::InvalidCheckout,
      "The booking total does not match its tickets"
    )
  end

  it "rejects a new session when too little reservation time remains" do
    booking.update!(expires_at: 10.minutes.from_now)

    expect(sessions).not_to receive(:create)

    expect {
      checkout
    }.to raise_error(
      StripeCheckout::InvalidCheckout,
      "This checkout could not be started in time"
    )
  end

  it "preserves the reservation when Stripe cannot be reached" do
    allow(sessions).to receive(:create)
      .and_raise(Stripe::APIConnectionError.new("Connection failed"))

    expect {
      checkout
    }.to raise_error(Stripe::APIConnectionError)

    expect(booking.reload).to be_pending_payment
    expect(booking.stripe_checkout_session_id).to be_nil
    expect(booking.tickets.count).to eq(0)
  end
end
