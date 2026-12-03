require "rails_helper"

RSpec.describe TicketCanceller do
  let(:organizer)  { create(:user, :organizer) }
  let(:attendee)   { create(:user) }
  let(:event)      { create(:event, status: :approved, organizer: organizer, starts_at: 1.week.from_now) }
  let(:tier)       { create(:ticket_tier, event: event, capacity: 10, tickets_sold: 0, price_cents: 0) }

  let(:booking) do
    Booking.create!(
      user:         attendee,
      event:        event,
      status:       :confirmed,
      total_cents:  0,
      currency:     "usd",
      confirmed_at: Time.current
    )
  end

  let(:ticket) do
    t = booking.tickets.create!(ticket_tier: tier)
    tier.update!(tickets_sold: 1)
    booking.booking_items.create!(
      ticket_tier:      tier,
      tier_name:        tier.name,
      quantity:         1,
      unit_price_cents: 0
    )
    t
  end

  describe "#call" do
    context "free ticket" do
      it "cancels the ticket and decrements tickets_sold" do
        ticket # create it
        expect { TicketCanceller.new(ticket).call }
          .to change { ticket.reload.cancelled_at }.from(nil)
          .and change { tier.reload.tickets_sold }.by(-1)
      end

      it "cancels the booking when it is the last active ticket" do
        ticket
        TicketCanceller.new(ticket).call
        expect(booking.reload).to be_cancelled
      end

      it "does not cancel the booking when other active tickets remain" do
        ticket
        ticket2 = booking.tickets.create!(ticket_tier: tier)
        tier.update!(tickets_sold: 2)
        booking.booking_items.find_by(ticket_tier: tier).update!(quantity: 2)

        TicketCanceller.new(ticket).call
        expect(booking.reload).to be_confirmed
      end

      it "raises NotCancellable if already cancelled" do
        ticket.update!(cancelled_at: Time.current)
        expect { TicketCanceller.new(ticket).call }
          .to raise_error(TicketCanceller::NotCancellable, /already been cancelled/)
      end

      it "raises NotCancellable if checked in" do
        ticket.update!(checked_in_at: Time.current)
        expect { TicketCanceller.new(ticket).call }
          .to raise_error(TicketCanceller::NotCancellable, /already been used/)
      end

      it "raises NotCancellable if event has started" do
        event.update_column(:starts_at, 1.hour.ago)
        expect { TicketCanceller.new(ticket).call }
          .to raise_error(TicketCanceller::NotCancellable, /already started/)
      end

      it "raises NotCancellable if booking is not confirmed" do
        booking.update!(status: :cancelled)
        expect { TicketCanceller.new(ticket).call }
          .to raise_error(TicketCanceller::NotCancellable, /not active/)
      end
    end

    context "paid ticket" do
      let(:paid_tier) { create(:ticket_tier, event: event, capacity: 10, tickets_sold: 0, price_cents: 1000) }

      let(:paid_booking) do
        Booking.create!(
          user:                      attendee,
          event:                     event,
          status:                    :confirmed,
          total_cents:               1000,
          currency:                  "usd",
          confirmed_at:              Time.current,
          stripe_payment_intent_id:  "pi_test_123"
        )
      end

      let(:paid_ticket) do
        t = paid_booking.tickets.create!(ticket_tier: paid_tier)
        paid_tier.update!(tickets_sold: 1)
        paid_booking.booking_items.create!(
          ticket_tier:      paid_tier,
          tier_name:        paid_tier.name,
          quantity:         1,
          unit_price_cents: 1000
        )
        t
      end

      it "issues a Stripe refund before mutating the DB" do
        allow(ENV).to receive(:fetch).with("STRIPE_SECRET_KEY").and_return("sk_test_fake")
        fake_refunds = instance_double(Stripe::RefundService)
        allow(fake_refunds).to receive(:create)

        fake_v1 = double(refunds: fake_refunds)
        fake_client = instance_double(Stripe::StripeClient, v1: fake_v1)
        allow(Stripe::StripeClient).to receive(:new).and_return(fake_client)

        paid_ticket
        TicketCanceller.new(paid_ticket).call

        expect(fake_refunds).to have_received(:create).with(
          { payment_intent: "pi_test_123", amount: 1000 },
          { idempotency_key: "refund-ticket-#{paid_ticket.id}" }
        )
        expect(paid_ticket.reload.cancelled_at).not_to be_nil
      end

      it "does not cancel if Stripe refund fails" do
        allow(ENV).to receive(:fetch).with("STRIPE_SECRET_KEY").and_return("sk_test_fake")
        fake_refunds = instance_double(Stripe::RefundService)
        allow(fake_refunds).to receive(:create).and_raise(Stripe::StripeError.new("network error"))

        fake_v1 = double(refunds: fake_refunds)
        fake_client = instance_double(Stripe::StripeClient, v1: fake_v1)
        allow(Stripe::StripeClient).to receive(:new).and_return(fake_client)

        paid_ticket
        expect { TicketCanceller.new(paid_ticket).call }
          .to raise_error(TicketCanceller::RefundFailed)

        expect(paid_ticket.reload.cancelled_at).to be_nil
        expect(paid_tier.reload.tickets_sold).to eq(1)
      end
    end

    context "waitlist promotion" do
      it "calls WaitlistNotifier after cancellation" do
        ticket
        allow(WaitlistNotifier).to receive(:call)
        TicketCanceller.new(ticket).call
        expect(WaitlistNotifier).to have_received(:call).with(tier)
      end
    end
  end
end
