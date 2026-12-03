require "rails_helper"

RSpec.describe "Organizer attendee check-in", type: :request do
  let(:organizer) { FactoryBot.create(:user, :organizer, name: "Olivia Organizer") }
  let(:event) { FactoryBot.create(:event, organizer: organizer, status: :approved, title: "AI Conference") }
  let(:tier) { FactoryBot.create(:ticket_tier, event: event, name: "General Admission") }
  let(:alice) { FactoryBot.create(:user, name: "Alice Smith", email: "alice@example.com") }
  let(:booking) { FactoryBot.create(:booking, user: alice, event: event) }
  let!(:tickets) { Array.new(4) { FactoryBot.create(:ticket, booking: booking, ticket_tier: tier) } }

  # Another organizer's event, where Alice also has a ticket.
  let(:other_organizer) { FactoryBot.create(:user, :organizer) }
  let(:other_event) { FactoryBot.create(:event, organizer: other_organizer, status: :approved, title: "Secret Gala") }
  let(:other_tier) { FactoryBot.create(:ticket_tier, event: other_event, name: "VIP Lounge") }
  let(:other_booking) { FactoryBot.create(:booking, user: alice, event: other_event) }
  let(:other_ticket) { FactoryBot.create(:ticket, booking: other_booking, ticket_tier: other_tier) }

  def log_in(user)
    post login_path, params: { email: user.email, password: "Password123!" }
  end

  def scan(ticket_or_token, at: event)
    token = ticket_or_token.is_a?(Ticket) ? ticket_or_token.qr_credential : ticket_or_token
    post event_check_in_qr_path(at), params: { qr_token: token }
  end

  def checked_in_flags
    tickets.map { |ticket| ticket.reload.checked_in? }
  end

  describe "authorization" do
    it "sends unauthenticated users to log in and checks nothing in" do
      get event_check_in_path(event)
      expect(response).to redirect_to(login_path)

      scan(tickets.first)
      expect(response).to redirect_to(login_path)

      post event_check_in_ticket_path(event, tickets.first.id)
      expect(response).to redirect_to(login_path)

      get event_check_in_search_path(event, q: "alice")
      expect(response).to redirect_to(login_path)

      expect(checked_in_flags).to all(be false)
    end

    it "does not let an attendee open the scanner or check in" do
      log_in(alice)

      get event_check_in_path(event)
      expect(response).to redirect_to(root_path)

      scan(tickets.first)
      expect(response).to redirect_to(root_path)
      expect(checked_in_flags).to all(be false)
    end

    it "does not let an admin who is not the organizer check in" do
      log_in(FactoryBot.create(:user, role: :admin))

      get event_check_in_path(event)
      expect(response).to redirect_to(root_path)
    end

    it "lets the organizer open their own event's check-in page" do
      log_in(organizer)

      get event_check_in_path(event)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Event Check-In", "AI Conference", "Scan QR", "Enter / Search Ticket")
      expect(response.body).to include("Checked In", "Remaining", "Total Tickets")
    end

    it "returns not found for another organizer's event on every endpoint" do
      log_in(organizer)
      other_ticket

      get event_check_in_path(other_event)
      expect(response).to have_http_status(:not_found)

      scan(other_ticket, at: other_event)
      expect(response).to have_http_status(:not_found)

      get event_check_in_ticket_path(other_event, other_ticket.id)
      expect(response).to have_http_status(:not_found)

      post event_check_in_ticket_path(other_event, other_ticket.id)
      expect(response).to have_http_status(:not_found)

      get event_check_in_search_path(other_event, q: "alice")
      expect(response).to have_http_status(:not_found)

      expect(other_ticket.reload).not_to be_checked_in
    end

    it "keeps a sudo account scoped to events it owns" do
      log_in(FactoryBot.create(:user, :sudo))

      get event_check_in_path(event)
      expect(response).to have_http_status(:not_found)
    end

    it "does not let an organizer check in another organizer's ticket via their own event URL" do
      log_in(organizer)

      post event_check_in_ticket_path(event, other_ticket.id)
      expect(response).to have_http_status(:not_found)

      scan(other_ticket)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("WRONG EVENT")
      expect(response.body).not_to include("Secret Gala", "VIP Lounge", other_ticket.ticket_code)

      expect(other_ticket.reload).not_to be_checked_in
    end

    it "only shows check-in links to the owning organizer" do
      log_in(organizer)
      get edit_event_path(event)
      expect(response.body).to include(event_check_in_path(event))

      log_in(other_organizer)
      get event_path(event)
      expect(response.body).not_to include(event_check_in_path(event))
    end
  end

  describe "QR check-in" do
    before { log_in(organizer) }

    it "checks in exactly the scanned ticket" do
      scan(tickets[1])

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("CHECKED IN", tickets[1].ticket_code, "General Admission")
      expect(response.body).to include("Booking", "##{booking.id}", "1 / 4 tickets checked in")
      expect(response.body).to include("Scan Next")
      expect(checked_in_flags).to eq([ false, true, false, false ])
      expect(tickets[1].reload.checked_in_by).to eq(organizer)
    end

    it "reports updated event totals for the dashboard" do
      scan(tickets[0])

      expect(response.body).to include('data-checked-in="1"', 'data-total="4"', 'data-remaining="3"')
    end

    it "identifies the checked-in ticket so its row can update without a reload" do
      get event_check_in_path(event)
      expect(response.body).to include(%(data-checkin-ticket-id="#{tickets[1].id}"))

      scan(tickets[1])
      expect(response.body).to include(%(data-checked-in-ticket-id="#{tickets[1].id}"))

      scan(tickets[1]) # already checked in: the row should still show Checked In
      expect(response.body).to include(%(data-checked-in-ticket-id="#{tickets[1].id}"))

      scan("BME1-#{'x' * 43}")
      expect(response.body).not_to include("data-checked-in-ticket-id")
    end

    it "rejects a QR code that is not a ticket" do
      scan("BME1-#{'x' * 43}")
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("INVALID TICKET", "not a valid BookMyEvent ticket")

      scan("https://example.com/whatever")
      expect(response.body).to include("INVALID TICKET")

      scan(tickets.first.id.to_s)
      expect(response.body).to include("INVALID TICKET")

      post event_check_in_qr_path(event)
      expect(response.body).to include("INVALID TICKET")

      post event_check_in_qr_path(event), params: { qr_token: [ tickets.first.qr_credential ] }
      expect(response.body).to include("INVALID TICKET")

      expect(checked_in_flags).to all(be false)
    end

    it "rejects a QR for another event owned by the same organizer" do
      second_event = FactoryBot.create(:event, organizer: organizer, status: :approved)
      second_ticket = FactoryBot.create(:ticket, ticket_tier: FactoryBot.create(:ticket_tier, event: second_event))

      scan(second_ticket)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("WRONG EVENT", "This ticket is not valid for this event.")
      expect(second_ticket.reload).not_to be_checked_in
    end

    it "rejects a duplicate scan and shows the original time" do
      scan(tickets.first)
      original = tickets.first.reload.checked_in_at

      scan(tickets.first)

      expect(response).to have_http_status(:conflict)
      expect(response.body).to include("ALREADY CHECKED IN", tickets.first.ticket_code, "Originally checked in")
      expect(response.body).not_to include("tickets checked in")
      expect(tickets.first.reload.checked_in_at).to eq(original)
    end

    it "rejects a ticket on a cancelled booking" do
      booking.update!(status: :cancelled)

      scan(tickets.first)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("TICKET NOT VALID")
      expect(tickets.first.reload).not_to be_checked_in
    end

    it "rejects tickets while the event is not published" do
      event.update_columns(status: Event.statuses[:pending])

      scan(tickets.first)

      expect(response.body).to include("TICKET NOT VALID")
      expect(tickets.first.reload).not_to be_checked_in
    end

    it "ignores a client-supplied ticket, event or user id" do
      post event_check_in_qr_path(event),
           params: { qr_token: "nope", ticket_id: tickets.first.id, event_id: event.id, user_id: organizer.id }

      expect(response.body).to include("INVALID TICKET")
      expect(checked_in_flags).to all(be false)
    end
  end

  describe "Ticket ID check-in" do
    before { log_in(organizer) }

    it "locates a ticket by its Ticket ID without checking it in" do
      get event_check_in_search_path(event, q: tickets[2].ticket_code)
      expect(response).to redirect_to(event_check_in_ticket_path(event, tickets[2].id))

      follow_redirect!

      expect(response.body).to include(
        "Ticket", tickets[2].ticket_code, "AI Conference", "General Admission", "Alice Smith", "Not Checked In", "CHECK IN"
      )
      expect(response.body).not_to include("alice@example.com")
      expect(tickets[2].reload).not_to be_checked_in
    end

    it "accepts Ticket IDs without the # and leading zeros" do
      get event_check_in_search_path(event, q: tickets[2].id.to_s)

      expect(response).to redirect_to(event_check_in_ticket_path(event, tickets[2].id))
    end

    it "checks in only that ticket after the organizer confirms" do
      post event_check_in_ticket_path(event, tickets[2].id)

      expect(response).to redirect_to(event_check_in_ticket_path(event, tickets[2].id))
      follow_redirect!
      expect(response.body).to include("CHECKED IN", "1 / 4 tickets checked in")
      expect(response.body).not_to include(%(action="#{event_check_in_ticket_path(event, tickets[2].id)}"))
      expect(checked_in_flags).to eq([ false, false, true, false ])
    end

    it "fails safely for unknown Ticket IDs" do
      get event_check_in_ticket_path(event, 99_999_999)
      expect(response).to have_http_status(:not_found)

      get event_check_in_ticket_path(event, "abc")
      expect(response).to have_http_status(:not_found)

      post event_check_in_ticket_path(event, 99_999_999)
      expect(response).to have_http_status(:not_found)

      get event_check_in_search_path(event, q: "#99999999")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("No ticket with that ID for this event.")
    end

    it "never finds a ticket that belongs to another event" do
      get event_check_in_search_path(event, q: other_ticket.ticket_code)
      expect(response.body).to include("No ticket with that ID for this event.")

      get event_check_in_ticket_path(event, other_ticket.id)
      expect(response).to have_http_status(:not_found)

      post event_check_in_ticket_path(event, other_ticket.id)
      expect(response).to have_http_status(:not_found)
      expect(other_ticket.reload).not_to be_checked_in
    end

    it "rejects a duplicate manual check-in" do
      post event_check_in_ticket_path(event, tickets[0].id)
      original = tickets[0].reload.checked_in_at

      post event_check_in_ticket_path(event, tickets[0].id)
      follow_redirect!

      expect(response.body).to include("ALREADY CHECKED IN", "Originally checked in")
      expect(tickets[0].reload.checked_in_at).to eq(original)
    end

    it "shows a cancelled booking's ticket as not valid without a check-in button" do
      booking.update!(status: :cancelled)

      get event_check_in_ticket_path(event, tickets[0].id)
      expect(response.body).to include("Not valid")
      expect(response.body).not_to include(%(action="#{event_check_in_ticket_path(event, tickets[0].id)}"))

      post event_check_in_ticket_path(event, tickets[0].id)
      follow_redirect!
      expect(response.body).to include("TICKET NOT VALID")
      expect(tickets[0].reload).not_to be_checked_in
    end
  end

  describe "attendee search" do
    before do
      other_ticket
      log_in(organizer)
    end

    it "finds the purchaser by email and lists all of their tickets for this event" do
      get event_check_in_search_path(event, q: "ALICE@example")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Alice Smith", "alice@example.com", "Booking ##{booking.id}", "0 / 4 checked in")
      tickets.each { |ticket| expect(response.body).to include(ticket.ticket_code) }
    end

    it "finds the purchaser by name, case-insensitively" do
      get event_check_in_search_path(event, q: "alice smi")

      expect(response.body).to include("Alice Smith")
    end

    it "never exposes the purchaser's bookings or tickets for other events" do
      get event_check_in_search_path(event, q: "alice")

      expect(response.body).not_to include(other_ticket.ticket_code)
      expect(response.body).not_to include("Booking ##{other_booking.id}")
      expect(response.body).not_to include("Secret Gala", "VIP Lounge")
    end

    it "does not list attendees of other events or other users" do
      bob = FactoryBot.create(:user, name: "Bob Jones", email: "bob@example.com")
      FactoryBot.create(:ticket, ticket_tier: other_tier, booking: FactoryBot.create(:booking, user: bob, event: other_event))

      get event_check_in_search_path(event, q: "bob")
      expect(response.body).to include("No attendees for this event match")

      get event_check_in_search_path(event, q: "alice")
      expect(response.body).not_to include("Bob Jones")
    end

    it "treats SQL wildcards literally" do
      get event_check_in_search_path(event, q: "%%")

      expect(response.body).to include("No attendees for this event match")
      expect(response.body).not_to include("Alice Smith")
    end

    it "asks for at least two characters" do
      get event_check_in_search_path(event, q: "a")

      expect(response.body).to include("at least 2 characters")
      expect(response.body).not_to include("Booking ##{booking.id}")
    end

    it "escapes user-controlled values" do
      alice.update_columns(name: "<script>alert(1)</script>")

      get event_check_in_search_path(event, q: "alice@")

      expect(response.body).not_to include("<script>alert(1)</script>")
      expect(response.body).to include("&lt;script&gt;alert(1)&lt;/script&gt;")
    end

    it "checks in each ticket independently from the results" do
      post event_check_in_ticket_path(event, tickets[1].id), params: { return_to: "search", q: "alice" }

      expect(response).to redirect_to(event_check_in_search_path(event, q: "alice"))
      follow_redirect!
      expect(response.body).to include("CHECKED IN", "1 / 4 checked in")
      expect(checked_in_flags).to eq([ false, true, false, false ])

      post event_check_in_ticket_path(event, tickets[3].id), params: { return_to: "search", q: "alice" }
      follow_redirect!
      expect(response.body).to include("2 / 4 checked in")
      expect(checked_in_flags).to eq([ false, true, false, true ])
    end

    it "does not redirect anywhere other than its own pages" do
      post event_check_in_ticket_path(event, tickets[0].id), params: { return_to: "https://evil.example", q: "alice" }

      expect(response).to redirect_to(event_check_in_ticket_path(event, tickets[0].id))
    end
  end

  describe "live status polling" do
    def poll(since: nil, at: event)
      get event_check_in_status_path(at), params: { since: since }.compact, headers: { "Accept" => "application/json" }
      response.parsed_body
    end

    it "requires the event's organizer" do
      poll
      expect(response).to redirect_to(login_path)

      log_in(alice)
      poll
      expect(response).to redirect_to(root_path)

      log_in(other_organizer)
      poll
      expect(response).to have_http_status(:not_found)
    end

    context "as the organizer" do
      before { log_in(organizer) }

      it "returns event totals and a cursor, and is not cached" do
        body = poll

        expect(response).to have_http_status(:ok)
        expect(response.headers["Cache-Control"]).to include("no-store")
        expect(body["stats"]).to eq("checked_in" => 0, "remaining" => 4, "total" => 4)
        expect(body["checked_in_ticket_ids"]).to eq([])
        expect(Time.iso8601(body["cursor"])).to be_within(5.seconds).of(Time.current)
      end

      it "reports tickets checked in on another device since the last poll" do
        cursor = poll["cursor"]
        TicketCheckInService.call(ticket: tickets[2], organizer: organizer, event: event)

        body = poll(since: cursor)

        expect(body["checked_in_ticket_ids"]).to eq([ tickets[2].id ])
        expect(body["stats"]).to eq("checked_in" => 1, "remaining" => 3, "total" => 4)
      end

      it "does not re-send old check-ins once the cursor has moved past them" do
        TicketCheckInService.call(ticket: tickets[0], organizer: organizer, event: event)
        tickets[0].update_columns(checked_in_at: 1.minute.ago)

        expect(poll(since: Time.current.iso8601(6))["checked_in_ticket_ids"]).to eq([])
      end

      it "never includes tickets from other events" do
        second_event = FactoryBot.create(:event, organizer: organizer, status: :approved)
        second_ticket = FactoryBot.create(:ticket, ticket_tier: FactoryBot.create(:ticket_tier, event: second_event))
        cursor = poll["cursor"]
        TicketCheckInService.call(ticket: second_ticket, organizer: organizer, event: second_event)

        body = poll(since: cursor)

        expect(body["checked_in_ticket_ids"]).to eq([])
        expect(body["stats"]["checked_in"]).to eq(0)
      end

      it "ignores a malformed cursor" do
        TicketCheckInService.call(ticket: tickets[0], organizer: organizer, event: event)

        body = poll(since: "not-a-time'; DROP TABLE tickets;--")

        expect(response).to have_http_status(:ok)
        expect(body["checked_in_ticket_ids"]).to eq([])
        expect(body["stats"]["checked_in"]).to eq(1)
      end

      it "gives the check-in page a starting cursor and marks rows already checked in" do
        TicketCheckInService.call(ticket: tickets[0], organizer: organizer, event: event)

        get event_check_in_path(event)

        expect(response.body).to include(%(data-checkin-scanner-status-url-value="#{event_check_in_status_path(event)}"))
        expect(response.body).to match(/data-checkin-scanner-cursor-value="\d{4}-\d\d-\d\dT[^"]+"/)
        expect(response.body).to include(%(data-checkin-ticket-id="#{tickets[0].id}" data-checked-in="true"))
        expect(response.body).to include(%(data-checkin-ticket-id="#{tickets[1].id}">))
      end
    end
  end

  describe "attendance dashboard" do
    before { log_in(organizer) }

    it "shows event-wide counts that ignore unconfirmed bookings and other events" do
      other_ticket
      cancelled = FactoryBot.create(:booking, user: alice, event: event, status: :cancelled)
      FactoryBot.create(:ticket, booking: cancelled, ticket_tier: tier)
      scan(tickets[0])
      scan(tickets[1])

      get event_check_in_path(event)

      expect(response.body).to match(%r{<span data-checkin-scanner-target="checkedIn">2</span>\s*/\s*<span data-checkin-scanner-target="total">4</span>})
      expect(response.body).to include('<dd data-checkin-scanner-target="remaining">2</dd>')
      expect(response.body).to include(tickets[0].ticket_code, "Alice Smith")
      expect(response.body).not_to include(other_ticket.ticket_code)
    end

    it "does not run more queries as the number of tickets grows (no N+1)" do
      count_queries = lambda do |path|
        queries = 0
        counter = ->(*, payload) { queries += 1 unless payload[:name] == "SCHEMA" || payload[:cached] }
        ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { get path }
        queries
      end

      show_before = count_queries.call(event_check_in_path(event))
      search_before = count_queries.call(event_check_in_search_path(event, q: "example.com"))

      3.times do |index|
        user = FactoryBot.create(:user, name: "Guest #{index}")
        extra = FactoryBot.create(:booking, user: user, event: event)
        2.times { FactoryBot.create(:ticket, booking: extra, ticket_tier: tier) }
      end

      expect(count_queries.call(event_check_in_path(event))).to eq(show_before)
      expect(count_queries.call(event_check_in_search_path(event, q: "example.com"))).to eq(search_before)
    end
  end

  describe "attendee ticket page" do
    before { log_in(alice) }

    it "lists tickets compactly with a Show QR button per ticket and no inline QR codes" do
      get my_tickets_path

      expect(response.body).not_to include("<svg class=\"ticket-qr__svg")
      expect(response.body.scan(/>Show QR</).size).to eq(4)
      expect(response.body).to include("Show QR codes", "0 / 4 checked in", "Not Checked In", "General Admission")
      tickets.each do |ticket|
        expect(response.body).to include(%(data-ticket-qr-url-param="#{my_ticket_qr_path(ticket)}"))
      end
    end

    it "summarizes each booking on one pass with its ticket list collapsed" do
      big_booking = FactoryBot.create(:booking, user: alice, event: event)
      6.times { FactoryBot.create(:ticket, booking: big_booking, ticket_tier: tier) }

      get my_tickets_path

      expect(response.body).to include("4 × General Admission", "6 × General Admission")
      expect(response.body.scan(/<details class="ticket-list/).size).to eq(2)
      expect(response.body).not_to match(/<details class="ticket-list[^>]*\bopen\b/)
      expect(response.body.scan(/>Show QR</).size).to eq(10)
    end

    it "gives each booking its own colour, even for the same event" do
      second = FactoryBot.create(:booking, user: alice, event: event)
      FactoryBot.create(:ticket, booking: second, ticket_tier: tier)

      get my_tickets_path

      hues = response.body.scan(/class="ticket-stub booking-pass[^"]*" style="--hue: (\d+)"/).flatten
      expect(hues.size).to eq(2)
      expect(hues.uniq.size).to eq(2)
    end

    it "serves each ticket's own QR code as an uncached SVG" do
      tickets.each do |ticket|
        get my_ticket_qr_path(ticket)

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("image/svg+xml")
        expect(response.headers["Cache-Control"]).to include("no-store")
        expect(response.body).to eq(ApplicationController.helpers.ticket_qr_svg(ticket))
      end
    end

    it "keeps each ticket's QR stable across requests" do
      get my_ticket_qr_path(tickets[0])
      first = response.body

      get my_ticket_qr_path(tickets[0])
      expect(response.body).to eq(first)

      get my_ticket_qr_path(tickets[1])
      expect(response.body).not_to eq(first)
    end

    it "never serves another user's QR code or one for an unconfirmed booking" do
      get my_ticket_qr_path(other_ticket) # Alice's, other event: allowed
      expect(response).to have_http_status(:ok)

      bob = FactoryBot.create(:user)
      bobs_ticket = FactoryBot.create(:ticket, ticket_tier: tier, booking: FactoryBot.create(:booking, user: bob, event: event))
      get my_ticket_qr_path(bobs_ticket)
      expect(response).to have_http_status(:not_found)

      booking.update!(status: :cancelled)
      get my_ticket_qr_path(tickets[0])
      expect(response).to have_http_status(:not_found)

      get my_ticket_qr_path(999_999_999)
      expect(response).to have_http_status(:not_found)
    end

    it "requires the attendee to be logged in for QR codes" do
      delete logout_path
      get my_ticket_qr_path(tickets[0])

      expect(response).to redirect_to(login_path)
    end

    it "does not put the credential, digest or nonce in the page" do
      get my_tickets_path

      tickets.each do |ticket|
        expect(response.body).not_to include(ticket.qr_credential)
        expect(response.body).not_to include(ticket.qr_token_digest)
        expect(response.body).not_to include(ticket.qr_nonce)
      end
    end

    it "shows Checked In for only the admitted ticket" do
      TicketCheckInService.call(ticket: tickets[0], organizer: organizer, event: event)

      get my_tickets_path

      expect(response.body.scan(/>Checked In</).size).to eq(1)
      expect(response.body.scan(/>Not Checked In</).size).to eq(3)
    end
  end
end
