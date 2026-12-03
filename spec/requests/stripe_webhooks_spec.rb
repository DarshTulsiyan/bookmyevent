require "rails_helper"
require "openssl"

RSpec.describe "Stripe webhooks", type: :request do
  let(:secret) { "whsec_test_example" }
  let(:event) { FactoryBot.create(:event, status: :approved) }

  let(:tier) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
      capacity: 3,
      price: "12.50"
    )
  end

  let(:booking) do
    record = Booking.reserve!(
      user: FactoryBot.create(:user),
      event: event,
      tickets_by_tier: { tier.id => 2 }
    )

    record.update!(
      stripe_checkout_session_id: "cs_test_booking"
    )

    record
  end

  before do
    allow(ENV).to receive(:fetch).and_call_original

    allow(ENV).to receive(:fetch)
      .with("STRIPE_WEBHOOK_SECRET")
      .and_return(secret)
  end

  def send_webhook(
    event_id: "evt_test_paid",
    type: "checkout.session.completed",
    session_status: "complete",
    payment_status: "paid",
    amount: 2500
  )
    payload = {
      id: event_id,
      object: "event",
      type: type,
      livemode: false,
      data: {
        object: {
          id: "cs_test_booking",
          object: "checkout.session",
          livemode: false,
          client_reference_id: booking.id.to_s,
          amount_total: amount,
          currency: "usd",
          status: session_status,
          payment_status: payment_status,
          payment_intent: payment_status == "paid" ? "pi_test_booking" : nil
        }
      }
    }.to_json

    timestamp = Time.current.to_i

    signature = OpenSSL::HMAC.hexdigest(
      "SHA256",
      secret,
      "#{timestamp}.#{payload}"
    )

    post "/stripe/webhook",
         params: payload,
         headers: {
           "CONTENT_TYPE" => "application/json",
           "Stripe-Signature" => "t=#{timestamp},v1=#{signature}"
         }
  end

  it "confirms payment and issues the reserved tickets" do
    booking

    expect {
      send_webhook
    }.to change(Ticket, :count).by(2)

    expect(response).to have_http_status(:ok)
    expect(booking.reload).to be_confirmed
    expect(booking.stripe_payment_intent_id).to eq("pi_test_booking")
    expect(tier.reload.tickets_sold).to eq(2)
    expect(tier.reserved_quantity).to eq(0)
    expect(tier.seats_left).to eq(1)
  end

  it "processes repeated notifications without duplicate tickets" do
    send_webhook
    expect(response).to have_http_status(:ok)

    expect {
      send_webhook
      send_webhook(event_id: "evt_test_paid_again")
    }.not_to change(Ticket, :count)

    expect(response).to have_http_status(:ok)
    expect(booking.tickets.count).to eq(2)
    expect(tier.reload.tickets_sold).to eq(2)
  end

  it "releases seats after Stripe confirms checkout expiry" do
    booking

    send_webhook(
      event_id: "evt_test_expired",
      type: "checkout.session.expired",
      session_status: "expired",
      payment_status: "unpaid"
    )

    expect(response).to have_http_status(:ok)
    expect(booking.reload).to be_expired
    expect(booking.tickets.count).to eq(0)
    expect(tier.reload.tickets_sold).to eq(0)
    expect(tier.seats_left).to eq(3)
  end

  it "rejects an invalid signature" do
    post "/stripe/webhook",
         params: "{}",
         headers: {
           "CONTENT_TYPE" => "application/json",
           "Stripe-Signature" => "invalid"
         }

    expect(response).to have_http_status(:bad_request)
    expect(Ticket.count).to eq(0)
  end

  it "does not confirm a payment with the wrong amount" do
    booking

    expect {
      send_webhook(amount: 1)
    }.not_to change(Ticket, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(booking.reload).to be_pending_payment

    receipt = StripeWebhookEvent.find_by!(
      stripe_event_id: "evt_test_paid"
    )
    expect(receipt.processed_at).to be_nil
  end

  it "does not treat an unpaid checkout as successful" do
    booking

    send_webhook(payment_status: "unpaid")

    expect(response).to have_http_status(:unprocessable_content)
    expect(booking.reload).to be_pending_payment
    expect(booking.tickets.count).to eq(0)
  end
end
