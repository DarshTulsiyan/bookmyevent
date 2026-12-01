
require "rails_helper"

RSpec.describe StripeCheckoutCancellation do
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

  def cancel_checkout
    described_class.new(
      booking,
      sessions: sessions
    ).call
  end

  it "expires the Stripe session before cancelling the booking" do
    booking.update!(
      stripe_checkout_session_id: "cs_test_example"
    )

    open_session = Stripe::Checkout::Session.construct_from(
      id: "cs_test_example",
      status: "open"
    )

    expired_session = Stripe::Checkout::Session.construct_from(
      id: "cs_test_example",
      status: "expired"
    )

    expect(sessions).to receive(:retrieve)
      .with("cs_test_example")
      .and_return(open_session)

    expect(sessions).to receive(:expire)
      .with("cs_test_example")
      .and_return(expired_session)

    expect(cancel_checkout).to eq(booking)

    expect(booking.reload).to be_cancelled
    expect(tier.reload.reserved_quantity).to eq(0)
  end

  it "does not cancel a booking if Stripe checkout is already complete" do
    booking.update!(
      stripe_checkout_session_id: "cs_test_example"
    )

    complete_session = Stripe::Checkout::Session.construct_from(
      id: "cs_test_example",
      status: "complete"
    )

    expect(sessions).to receive(:retrieve)
      .with("cs_test_example")
      .and_return(complete_session)

    expect(sessions).not_to receive(:expire)

    expect {
      cancel_checkout
    }.to raise_error(
      StripeCheckoutCancellation::CancellationError,
      "Payment has already been completed"
    )

    expect(booking.reload).to be_pending_payment
    expect(tier.reload.reserved_quantity).to eq(2)
  end

  it "cancels a booking when no Stripe session was created" do
    expect(sessions).not_to receive(:retrieve)
    expect(sessions).not_to receive(:expire)

    expect(cancel_checkout).to eq(booking)

    expect(booking.reload).to be_cancelled
    expect(tier.reload.reserved_quantity).to eq(0)
  end

  it "cancels a booking when the Stripe session is already expired" do
    booking.update!(
      stripe_checkout_session_id: "cs_test_example"
    )

    expired_session = Stripe::Checkout::Session.construct_from(
      id: "cs_test_example",
      status: "expired"
    )

    expect(sessions).to receive(:retrieve)
      .with("cs_test_example")
      .and_return(expired_session)

    expect(sessions).not_to receive(:expire)

    cancel_checkout

    expect(booking.reload).to be_cancelled
    expect(tier.reload.reserved_quantity).to eq(0)
  end

  it "preserves the reservation when Stripe is unavailable" do
    booking.update!(
      stripe_checkout_session_id: "cs_test_example"
    )

    expect(sessions).to receive(:retrieve)
      .with("cs_test_example")
      .and_raise(Stripe::APIConnectionError.new("Connection failed"))

    expect {
      cancel_checkout
    }.to raise_error(Stripe::APIConnectionError)

    expect(booking.reload).to be_pending_payment
    expect(tier.reload.reserved_quantity).to eq(2)
  end

  it "rejects cancellation of an already confirmed booking" do
    booking.update!(status: :confirmed)

    expect(sessions).not_to receive(:retrieve)
    expect(sessions).not_to receive(:expire)

    expect {
      cancel_checkout
    }.to raise_error(
      StripeCheckoutCancellation::CancellationError,
      "This booking cannot be cancelled"
    )

    expect(booking.reload).to be_confirmed
  end


it "rejects cancellation when Stripe returns an unexpected session status" do
  booking.update!(stripe_checkout_session_id: "cs_test_example")

  session = Stripe::Checkout::Session.construct_from(
    id: "cs_test_example",
    status: "unknown"
  )

  expect(sessions).to receive(:retrieve)
    .with("cs_test_example")
    .and_return(session)

  expect(sessions).not_to receive(:expire)

  expect {
    cancel_checkout
  }.to raise_error(
    StripeCheckoutCancellation::CancellationError,
    "Unable to cancel this checkout"
  )

  expect(booking.reload).to be_pending_payment
  expect(tier.reload.reserved_quantity).to eq(2)
end


it "preserves the booking if Stripe does not confirm expiration" do
  booking.update!(stripe_checkout_session_id: "cs_test_example")

  open_session = Stripe::Checkout::Session.construct_from(
    id: "cs_test_example",
    status: "open"
  )

  expect(sessions).to receive(:retrieve)
    .with("cs_test_example")
    .and_return(open_session)

  expect(sessions).to receive(:expire)
    .with("cs_test_example")
    .and_return(open_session)

  expect {
    cancel_checkout
  }.to raise_error(
    StripeCheckoutCancellation::CancellationError,
    "Stripe checkout could not be expired"
  )

  expect(booking.reload).to be_pending_payment
  expect(tier.reload.reserved_quantity).to eq(2)
end

end
