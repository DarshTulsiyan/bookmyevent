# frozen_string_literal: true

Given("an approved event {string} with a free tier {string} (capacity {int})") do |event_title, tier_name, cap|
  @event = FactoryBot.create(:event, title: event_title, status: :approved,
                                     starts_at: 2.weeks.from_now)
  @tier  = FactoryBot.create(:ticket_tier, event: @event, name: tier_name,
                                           capacity: cap, price_cents: 0)
end

Given("I am logged in as an attendee") do
  @attendee = FactoryBot.create(:user)
  visit login_path
  fill_in "Email",    with: @attendee.email
  fill_in "Password", with: "Password123!"
  click_button "Log in"
end

Given("I have a confirmed booking with {int} General ticket") do |qty|
  booking = Booking.place!(user: @attendee, event: @event,
                           tickets_by_tier: { @tier.id => qty })
  @booking = booking
  @ticket  = booking.tickets.first
end

Given("I have a confirmed booking with {int} General tickets") do |qty|
  booking = Booking.place!(user: @attendee, event: @event,
                           tickets_by_tier: { @tier.id => qty })
  @booking = booking
  @ticket  = booking.tickets.first
end

Given("the ticket has been checked in") do
  @ticket.update_columns(checked_in_at: Time.current, checked_in_by: @attendee.id)
end

Given("the event has already started") do
  @event.update_column(:starts_at, 1.hour.ago)
end

When("I cancel ticket \#{int}") do |_n|
  visit my_tickets_path
  within("#ticket_row_#{@ticket.id}") do
    click_button "Cancel ticket"
  end
end

When("I try to cancel ticket \#{int}") do |_n|
  delete cancel_ticket_path(@ticket), headers: { "Accept" => "text/html" }
end

Then("the ticket should be cancelled") do
  expect(@ticket.reload.cancelled_at).not_to be_nil
end

Then("the ticket should not be cancelled") do
  expect(@ticket.reload.cancelled_at).to be_nil
end

Then("the General tier should have {int} more seat available") do |_n|
  original_sold = @tier.tickets_sold + 1
  expect(@tier.reload.tickets_sold).to eq(original_sold - 1)
end

Then("I should see a cancellation confirmation") do
  expect(page).to have_content("Cancelled")
end

Then("I should see an error {string}") do |message|
  visit my_tickets_path
  expect(page).to have_content(message).or have_content("not cancellable")
end

Then("the booking should be cancelled") do
  expect(@booking.reload.status).to eq("cancelled")
end
