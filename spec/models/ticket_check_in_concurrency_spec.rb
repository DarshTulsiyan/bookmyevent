require "rails_helper"
require "timeout"

# Real threads on separate database connections, so transactional tests are
# disabled and records are cleaned up by hand (same approach as
# booking_concurrency_spec.rb).
RSpec.describe "Concurrent ticket check-ins", type: :model do
  self.use_transactional_tests = false

  before do
    @organizer = FactoryBot.create(:user, :organizer)
    @event = FactoryBot.create(:event, organizer: @organizer, status: :approved)
    @tier = FactoryBot.create(:ticket_tier, event: @event)
    @attendee = FactoryBot.create(:user)
    @booking = FactoryBot.create(:booking, user: @attendee, event: @event)
    @tickets = Array.new(2) { FactoryBot.create(:ticket, booking: @booking, ticket_tier: @tier) }
  end

  after do
    Ticket.where(booking_id: @booking.id).delete_all
    Booking.where(id: @booking.id).delete_all
    TicketTier.where(event: @event).delete_all
    Event.where(id: @event.id).delete_all
    User.where(id: [ @organizer.id, @attendee.id ]).delete_all
  end

  def race(count, ticket_id)
    ready = Queue.new
    start = Queue.new
    threads = Array.new(count) do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          # Each "device" loads its own copy, as separate requests would.
          ticket = Ticket.find(ticket_id)
          organizer = User.find(@organizer.id)
          event = Event.find(@event.id)
          ready << true
          start.pop
          TicketCheckInService.call(ticket: ticket, organizer: organizer, event: event).status
        end
      end
    end

    Timeout.timeout(15) do
      count.times { ready.pop }
      count.times { start << true }
      threads.map(&:value)
    end
  ensure
    threads&.each { |thread| thread.kill if thread.alive? }
    threads&.each(&:join)
  end

  it "lets exactly one of two simultaneous scans of the same QR succeed" do
    results = race(2, @tickets.first.id)

    expect(results).to contain_exactly(:checked_in, :already_checked_in)
    expect(@tickets.first.reload).to be_checked_in
    expect(@tickets.last.reload).not_to be_checked_in
  end

  it "lets exactly one of five simultaneous attempts succeed" do
    results = race(5, @tickets.first.id)

    expect(results.count(:checked_in)).to eq(1)
    expect(results.count(:already_checked_in)).to eq(4)
  end
end
