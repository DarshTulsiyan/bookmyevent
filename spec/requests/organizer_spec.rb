
require "rails_helper"

RSpec.describe "Organizer dashboard", type: :request do
  let(:organizer) { FactoryBot.create(:user, role: :organizer) }
  let(:attendee) { FactoryBot.create(:user, role: :attendee) }

  let(:event) do
    FactoryBot.create(:event, organizer: organizer, status: :approved)
  end

  let(:tier) do
    FactoryBot.create(
      :ticket_tier,
      event: event,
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

  def create_pending_booking(user:, event:, tier:, quantity:)
    Booking.reserve!(
      user: user,
      event: event,
      tickets_by_tier: { tier.id => quantity }
    )
  end

  def create_confirmed_booking(user:, event:, tier:, quantity:)
    booking = create_pending_booking(
      user: user,
      event: event,
      tier: tier,
      quantity: quantity
    )

    booking.update!(status: :confirmed)
    tier.update!(tickets_sold: tier.tickets_sold + quantity)

    booking
  end

  describe "access control" do
    it "allows organizers to access the dashboard" do
      log_in(organizer)

      get organizer_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sales Dashboard")
    end

    it "does not allow attendees to access the dashboard" do
      log_in(attendee)

      get organizer_dashboard_path

      expect(response).to redirect_to(root_path)
    end

    it "requires login" do
      get organizer_dashboard_path

      expect(response).to redirect_to(login_path)
    end
  end

  describe "dashboard content" do
    before { log_in(organizer) }

    it "shows an empty state when the organizer has no events" do
      get organizer_dashboard_path

      page_text = Nokogiri::HTML(response.body).text.squish

      expect(response).to have_http_status(:ok)
      expect(page_text).to include("No events yet")
    end

    it "shows confirmed revenue and tickets sold" do
      create_confirmed_booking(
        user: attendee,
        event: event,
        tier: tier,
        quantity: 2
      )

      get organizer_dashboard_path

      page_text = Nokogiri::HTML(response.body).text.squish

      expect(page_text).to include("$25.00")
      expect(page_text).to include("Tickets Sold 2")
    end

    it "counts pending bookings as reserved seats, not confirmed sales" do
      create_pending_booking(
        user: attendee,
        event: event,
        tier: tier,
        quantity: 2
      )

      get organizer_dashboard_path

      page_text = Nokogiri::HTML(response.body).text.squish

      expect(page_text).to include("Confirmed Revenue $0.00")
      expect(page_text).to include("Tickets Sold 0")
      expect(page_text).to include("Reserved Seats 2")
    end

    it "calculates sales separately for each ticket tier" do
      vip_tier = FactoryBot.create(
        :ticket_tier,
        event: event,
        name: "VIP",
        capacity: 10,
        price: "25.00"
      )
      tier.update!(name: "General")

      create_confirmed_booking(
        user: attendee,
        event: event,
        tier: tier,
        quantity: 2
      )

      create_confirmed_booking(
        user: attendee,
        event: event,
        tier: vip_tier,
        quantity: 1
      )

      get organizer_dashboard_path

      document = Nokogiri::HTML(response.body)
      rows = document.css("table tbody tr").map do |row|
        row.css("td").map { |cell| cell.text.squish }
      end

      expect(response).to have_http_status(:ok)
      expect(rows).to include([ "General", "2", "$25.00", "0", "8" ])
      expect(rows).to include([ "VIP", "1", "$25.00", "0", "9" ])
    end

    it "uses the captured booking-item price instead of the current tier price" do
      create_confirmed_booking(
        user: attendee,
        event: event,
        tier: tier,
        quantity: 2
      )

      tier.update!(price: "20.00")

      get organizer_dashboard_path

      page_text = Nokogiri::HTML(response.body).text.squish

      expect(page_text).to include("$25.00")
      expect(page_text).not_to include("$40.00")
    end

    it "does not show another organizer's events or sales" do
      another_organizer = FactoryBot.create(:user, role: :organizer)

      another_event = FactoryBot.create(
        :event,
        organizer: another_organizer,
        status: :approved
      )

      another_tier = FactoryBot.create(
        :ticket_tier,
        event: another_event,
        capacity: 10,
        price: "50.00"
      )

      create_confirmed_booking(
        user: attendee,
        event: another_event,
        tier: another_tier,
        quantity: 2
      )

      get organizer_dashboard_path

      page_text = Nokogiri::HTML(response.body).text.squish

      expect(page_text).not_to include(another_event.title)
      expect(page_text).not_to include("$100.00")
    end
  end
end
