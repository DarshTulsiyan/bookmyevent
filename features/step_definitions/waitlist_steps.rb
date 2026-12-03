# frozen_string_literal: true

Given("attendee A has booked the only {word} ticket") do |_tier_name|
  @attendee_a = FactoryBot.create(:user)
  @booking_a  = Booking.place!(user: @attendee_a, event: @event,
                                tickets_by_tier: { @tier.id => 1 })
  @ticket_a   = @booking_a.tickets.first
end

Given("the {word} tier is sold out") do |_tier_name|
  expect(@tier.reload.available_seats).to eq(0)
end

Given("I am logged in as attendee B") do
  @attendee_b = FactoryBot.create(:user)
  visit login_path
  fill_in "Email",    with: @attendee_b.email
  fill_in "Password", with: "Password123!"
  click_button "Log in"
end

Given("I am on the waitlist for {word}") do |_tier_name|
  @waitlist_entry = WaitlistEntry.create!(user: @attendee_b, event: @event,
                                          ticket_tier: @tier, status: :waiting)
end

Given("attendee B and attendee C are both on the waitlist in that order") do
  @attendee_b = FactoryBot.create(:user)
  @attendee_c = FactoryBot.create(:user)
  @entry_b = WaitlistEntry.create!(user: @attendee_b, event: @event,
                                   ticket_tier: @tier, status: :waiting,
                                   created_at: 1.minute.ago)
  @entry_c = WaitlistEntry.create!(user: @attendee_c, event: @event,
                                   ticket_tier: @tier, status: :waiting,
                                   created_at: Time.current)
end

Given("attendee A books a second ticket (capacity now {int})") do |new_cap|
  @tier.update_column(:capacity, new_cap)
  booking2 = Booking.place!(user: @attendee_a, event: @event,
                             tickets_by_tier: { @tier.id => 1 })
  @ticket_a2 = booking2.tickets.first
end

When("I join the waitlist for {word}") do |_tier_name|
  visit event_path(@event)
  click_button "Join waitlist"
end

When("I leave the waitlist for {word}") do |_tier_name|
  visit event_path(@event)
  click_button "Leave waitlist"
end

When("attendee A cancels their {word} ticket") do |_tier_name|
  TicketCanceller.new(@ticket_a).call
end

When("attendee A cancels both tickets one by one") do
  TicketCanceller.new(@ticket_a).call
  TicketCanceller.new(@ticket_a2).call
end

Then("I should see {string} on the event page") do |text|
  visit event_path(@event)
  expect(page).to have_content(text)
end

Then("a waitlist entry should exist for me") do
  expect(WaitlistEntry.exists?(user: @attendee_b, ticket_tier: @tier,
                               status: :waiting)).to be true
end

Then("I should have a confirmed {word} ticket") do |_tier_name|
  expect(@attendee_b.tickets.joins(:booking)
                    .where(bookings: { status: :confirmed })
                    .where(cancelled_at: nil).count).to eq(1)
end

Then("my waitlist entry should be converted") do
  expect(@waitlist_entry.reload.status).to eq("converted")
end

Then("I should no longer be on the waitlist") do
  expect(WaitlistEntry.exists?(user: @attendee_b, ticket_tier: @tier,
                               status: :waiting)).to be false
end

Then("my waitlist entry should be abandoned") do
  expect(@waitlist_entry.reload.status).to eq("abandoned")
end

Then("attendee B should have a confirmed ticket") do
  expect(@attendee_b.tickets.joins(:booking)
                    .where(bookings: { status: :confirmed })
                    .where(cancelled_at: nil).count).to eq(1)
end

Then("attendee C should have a confirmed ticket") do
  expect(@attendee_c.tickets.joins(:booking)
                    .where(bookings: { status: :confirmed })
                    .where(cancelled_at: nil).count).to eq(1)
end
