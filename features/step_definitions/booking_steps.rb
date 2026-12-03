Given("an approved concert has General and VIP tickets") do
  @concert = FactoryBot.create(:event, status: :approved)
  @general = FactoryBot.create(:ticket_tier, event: @concert, name: "General", capacity: 3)
  @vip = FactoryBot.create(:ticket_tier, event: @concert, name: "VIP", capacity: 2)
end

When("I book 2 General tickets and 1 VIP ticket") do
  visit event_path(@concert)
  fill_in "General quantity", with: 2
  fill_in "VIP quantity", with: 1
  click_button "Book tickets"
end

Then("I should see my three tickets grouped under one booking") do
  expect(page).to have_current_path(my_tickets_path)
  expect(page).to have_content("confirmed")
  expect(@attendee.bookings.count).to eq(1)
  expect(@attendee.tickets.count).to eq(3)
  @attendee.tickets.each do |ticket|
    expect(page).to have_content(ticket.ticket_code)
  end
  click_link "Events", exact: true
  click_link "My Tickets"
  expect(page).to have_content(@concert.title)
end

Then("the concert should have sold 2 General tickets and 1 VIP ticket") do
  expect(@general.reload.tickets_sold).to eq(2)
  expect(@vip.reload.tickets_sold).to eq(1)
end

Given("I am choosing concert tickets") do
  visit event_path(@concert)
  fill_in "General quantity", with: 1
  fill_in "VIP quantity", with: 1
end

Given("another attendee books all General tickets") do
  Booking.place!(user: FactoryBot.create(:user), event: @concert, tickets_by_tier: { @general.id => 3 })
end

When("I submit my concert ticket selection") do
  click_button "Book tickets"
end

Then("I should see a sold-out booking error") do
  expect(page).to have_css(
    '.flash-alert[role="alert"]',
    text: "General: Sold Out"
  )
end

Then("I should have no bookings") do
  expect(@attendee.bookings.count).to eq(0)
  expect(@vip.reload.tickets_sold).to eq(0)
end


Given("I have a pending booking for 2 General tickets") do
  @general.update!(price: "12.50")

  @booking = Booking.reserve!(
    user: @attendee,
    event: @concert,
    tickets_by_tier: { @general.id => 2 }
  )

  expect(@booking).to be_pending_payment
end

When("I visit my booking page") do
  visit booking_path(@booking)
end

When("I cancel my checkout") do
  click_button "Cancel checkout"
end

Then("my booking should be cancelled") do
  expect(@booking.reload).to be_cancelled
end

Then("the General tickets should be available again") do
  expect(@general.reload.reserved_quantity).to eq(0)
  expect(@general.reload.seats_left).to eq(3)
end

Then("I should see a checkout cancellation confirmation") do
  expect(page).to have_content(
    "Your checkout has been cancelled. Reserved seats are now available again."
  )
end


Given("I have a confirmed booking for 2 General tickets") do
  @booking = Booking.place!(
    user: @attendee,
    event: @concert,
    tickets_by_tier: { @general.id => 2 }
  )
end

Then("I should not see the cancel checkout button") do
  expect(page).not_to have_button("Cancel checkout")
end

Then("my booking should remain confirmed") do
  expect(@booking.reload).to be_confirmed
end


Given("the Stripe session is already expired") do
  @booking.update!(stripe_checkout_session_id: "cs_test_expired")

  @fake_sessions = Object.new

  def @fake_sessions.retrieve(_session_id)
    Struct.new(:status).new("expired")
  end

  def @fake_sessions.expire(_session_id)
    raise "Stripe expire should not be called for an already expired session"
  end
end

When("I process the checkout cancellation") do
  StripeCheckoutCancellation.new(
    @booking,
    sessions: @fake_sessions
  ).call
end


Given("another attendee reserves 1 General ticket") do
  @other_attendee = FactoryBot.create(:user)

  @other_booking = Booking.reserve!(
    user: @other_attendee,
    event: @concert,
    tickets_by_tier: { @general.id => 1 }
  )
end

Then("1 General ticket should remain reserved") do
  expect(@general.reload.reserved_quantity).to eq(1)
end

Then("2 General tickets should be available") do
  expect(@general.reload.seats_left).to eq(2)
end

Given("I am logged in to my organizer account") do
  @organizer = FactoryBot.create(:user, role: :organizer)

  @concert.update!(organizer: @organizer) if @concert

  visit login_path
  fill_in "Email", with: @organizer.email
  fill_in "Password", with: "Password123!"
  click_button "Log in"
end

Given("2 General tickets and 1 VIP ticket have been sold") do
  @general.update!(price: "12.50")
  @vip.update!(price: "25.00")

  [
    [ @general, 2 ],
    [ @vip, 1 ]
  ].each do |tier, quantity|
    booking = Booking.reserve!(
      user: FactoryBot.create(:user),
      event: @concert,
      tickets_by_tier: { tier.id => quantity }
    )

    booking.update!(status: :confirmed)
    tier.update!(tickets_sold: tier.tickets_sold + quantity)
  end
end

When("I visit the organizer dashboard") do
  visit organizer_dashboard_path
end

Then("I should see 3 tickets sold") do
  expect(page).to have_content("Tickets Sold")
  expect(page).to have_content("3")
end

Then("I should see $50.00 in confirmed revenue") do
  expect(page).to have_content("$50.00")
end

Then("I should see sales for each ticket tier") do
  expect(page).to have_content("General")
  expect(page).to have_content("VIP")

  within("table") do
    expect(page).to have_content("General")
    expect(page).to have_content("2")
    expect(page).to have_content("$25.00")

    expect(page).to have_content("VIP")
    expect(page).to have_content("1")
    expect(page).to have_content("$25.00")
  end
end

Given("another attendee has a pending booking for 2 General tickets") do
  @general.update!(price: "12.50")

  @other_attendee = FactoryBot.create(:user)

  @pending_booking = Booking.reserve!(
    user: @other_attendee,
    event: @concert,
    tickets_by_tier: { @general.id => 2 }
  )

  expect(@pending_booking).to be_pending_payment
end

Then("I should see 2 reserved seats") do
  expect(page).to have_content("Reserved Seats")
  expect(page).to have_content("2")
end

Then("I should see $0.00 in confirmed revenue") do
  expect(page).to have_content("$0.00")
end

Then("I should see 0 tickets sold") do
  expect(page).to have_content("Tickets Sold")
  expect(page).to have_content("0")
end

Given("another organizer has an approved concert with ticket sales") do
  @other_organizer = FactoryBot.create(:user, role: :organizer)

  @other_concert = FactoryBot.create(
    :event,
    organizer: @other_organizer,
    status: :approved
  )

  @other_tier = FactoryBot.create(
    :ticket_tier,
    event: @other_concert,
    name: "Other General",
    capacity: 10,
    price: "50.00"
  )

  @other_booking = Booking.reserve!(
    user: FactoryBot.create(:user),
    event: @other_concert,
    tickets_by_tier: { @other_tier.id => 2 }
  )

  @other_booking.update!(status: :confirmed)
  @other_tier.update!(tickets_sold: 2)
end

Then("I should not see the other organizer's concert") do
  expect(page).not_to have_content(@other_concert.title)
end

Then("I should not see the other organizer's revenue") do
  expect(page).not_to have_content("$100.00")
end
