require "rails_helper"

RSpec.describe "Event pricing review", type: :request do
  let(:organizer) { FactoryBot.create(:user, :organizer) }

  let(:event) do
    FactoryBot.create(:event, organizer: organizer, status: :draft)
  end

  let!(:tier) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
      name: "General",
      capacity: 10,
      price: "12.50"
    )
  end

  def log_in(user)
    post login_path, params: {
      email: user.email,
      password: "Password123!"
    }
  end

  %i[pending approved].each do |event_status|
    context "when the event is #{event_status}" do
      before do
        event.update!(status: event_status)
        log_in(organizer)
      end

      it "blocks price and tier detail updates" do
        patch event_tier_path(event, tier), params: {
          ticket_tier: {
            name: "Changed",
            capacity: 20,
            price: "99"
          }
        }

        expect(response).to redirect_to(edit_event_path(event))
        expect(tier.reload.name).to eq("General")
        expect(tier.capacity).to eq(10)
        expect(tier.price_cents).to eq(1250)
      end

      it "blocks adding replacement tiers" do
        expect {
          post event_tiers_path(event), params: {
            ticket_tier: {
              name: "Replacement",
              capacity: 5,
              price: "99"
            }
          }
        }.not_to change(TicketTier, :count)

        expect(response).to redirect_to(edit_event_path(event))
      end

      it "blocks deleting tiers" do
        expect {
          delete event_tier_path(event, tier)
        }.not_to change(TicketTier, :count)

        expect(response).to redirect_to(edit_event_path(event))
      end

      it "shows a read-only tier panel" do
        get edit_event_path(event)

        html = Nokogiri::HTML(response.body)
        panel = html.at_css("#ticket-tiers")

        expect(panel.text).to include("$12.50 USD")
        expect(panel.css("form")).to be_empty
        expect(response.body).to include("Withdraw and edit")
      end

      it "allows withdrawal followed by a price change" do
        patch withdraw_for_editing_event_path(event)

        expect(response).to redirect_to(edit_event_path(event))
        expect(event.reload).to be_draft

        patch event_tier_path(event, tier), params: {
          ticket_tier: { price: "25.99" }
        }

        expect(response).to redirect_to(edit_event_path(event))
        expect(tier.reload.price_cents).to eq(2599)

        get events_path
        expect(response.body).not_to include(event.title)
      end
    end
  end

  it "requires login to withdraw an event" do
    event.update!(status: :approved)

    patch withdraw_for_editing_event_path(event)

    expect(response).to redirect_to(login_path)
    expect(event.reload).to be_approved
  end

  it "prevents another organizer from withdrawing the event" do
    event.update!(status: :approved)
    log_in(FactoryBot.create(:user, :organizer))

    patch withdraw_for_editing_event_path(event)

    expect(response).to have_http_status(:not_found)
    expect(event.reload).to be_approved
  end

  it "prevents attendees from withdrawing the event" do
    event.update!(status: :approved)
    log_in(FactoryBot.create(:user))

    patch withdraw_for_editing_event_path(event)

    expect(response).to redirect_to(root_path)
    expect(event.reload).to be_approved
  end

  it "prevents withdrawal once a booking exists" do
    event.update!(status: :approved)

    Booking.place!(
      user: FactoryBot.create(:user),
      event: event,
      tickets_by_tier: { tier.id => 1 }
    )

    log_in(organizer)
    patch withdraw_for_editing_event_path(event)

    expect(response).to redirect_to(edit_event_path(event))
    expect(flash[:alert]).to include(
      "Events with bookings cannot be withdrawn"
    )
    expect(event.reload).to be_approved

    patch event_tier_path(event, tier), params: {
      ticket_tier: { price: "99" }
    }

    expect(tier.reload.price_cents).to eq(1250)
  end

  it "rejects stale booking submissions after withdrawal" do
    event.update!(status: :approved)
    log_in(organizer)
    patch withdraw_for_editing_event_path(event)

    log_in(FactoryBot.create(:user))

    expect {
      post bookings_path, params: {
        event_id: event.id,
        tickets_by_tier: { tier.id.to_s => "1" }
      }
    }.not_to change(Booking, :count)

    expect(flash[:alert]).to eq("Event not open")
    expect(tier.reload.tickets_sold).to eq(0)
  end
end
