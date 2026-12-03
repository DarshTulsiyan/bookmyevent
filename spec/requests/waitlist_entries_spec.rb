require "rails_helper"

RSpec.describe "Waitlist entries", type: :request do
  let(:organizer) { create(:user, :organizer) }
  let(:attendee)  { create(:user) }
  let(:event)     { create(:event, status: :approved, organizer: organizer, starts_at: 1.week.from_now) }
  let(:tier)      { create(:ticket_tier, event: event, capacity: 1, tickets_sold: 1, price_cents: 0) }

  def log_in(user)
    post "/login", params: { email: user.email, password: "Password123!" }
  end

  describe "POST /waitlist_entries (join)" do
    it "requires login" do
      post waitlist_entries_path, params: { ticket_tier_id: tier.id }
      expect(response).to redirect_to(login_path)
    end

    it "creates a waitlist entry for an attendee" do
      log_in(attendee)
      expect {
        post waitlist_entries_path, params: { ticket_tier_id: tier.id }
      }.to change { WaitlistEntry.count }.by(1)
      expect(response).to redirect_to(event_path(event))
      expect(flash[:notice]).to match(/waitlist/)
    end

    it "does not create a duplicate entry" do
      WaitlistEntry.create!(user: attendee, event: event, ticket_tier: tier, status: :waiting)
      log_in(attendee)
      expect {
        post waitlist_entries_path, params: { ticket_tier_id: tier.id }
      }.not_to change { WaitlistEntry.count }
      expect(response).to redirect_to(event_path(event))
    end

    it "returns 404 for a non-existent tier" do
      log_in(attendee)
      post waitlist_entries_path, params: { ticket_tier_id: 999999 }
      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 for a past event" do
      event.update_column(:starts_at, 1.hour.ago)
      log_in(attendee)
      post waitlist_entries_path, params: { ticket_tier_id: tier.id }
      expect(response).to have_http_status(:not_found)
    end

    it "does not allow organizers to join waitlist" do
      log_in(organizer)
      post waitlist_entries_path, params: { ticket_tier_id: tier.id }
      expect(response).to redirect_to(root_path)
    end
  end

  describe "DELETE /waitlist_entries/:id (leave)" do
    let!(:entry) do
      WaitlistEntry.create!(user: attendee, event: event, ticket_tier: tier, status: :waiting)
    end

    it "requires login" do
      delete waitlist_entry_path(entry)
      expect(response).to redirect_to(login_path)
    end

    it "abandons the entry" do
      log_in(attendee)
      delete waitlist_entry_path(entry)
      expect(entry.reload).to be_abandoned
      expect(response).to redirect_to(event_path(event))
      expect(flash[:notice]).to match(/left the waitlist/)
    end

    it "returns 404 for another user's entry" do
      other = create(:user)
      log_in(other)
      delete waitlist_entry_path(entry)
      expect(response).to have_http_status(:not_found)
      expect(entry.reload).to be_waiting
    end
  end
end
