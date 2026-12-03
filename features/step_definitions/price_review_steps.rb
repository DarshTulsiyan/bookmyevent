Given("an approved unbooked event with a priced tier exists") do
  @admin_event = FactoryBot.create(
    :event,
    title: "Pricing Review Concert",
    status: :approved
  )

  @priced_tier = FactoryBot.create(
    :ticket_tier,
    event: @admin_event,
    name: "General",
    price: "12.50"
  )
end

Then("the pricing controls are locked") do
  within("#ticket-tiers") do
    expect(page).not_to have_button("Add tier")
    expect(page).not_to have_button("Update tier")
    expect(page).not_to have_button("Delete tier")
  end
end

When("I withdraw the event for pricing changes") do
  click_button "Withdraw and edit"

  expect(@admin_event.reload).to be_draft

  visit events_path
  expect(page).not_to have_link(@admin_event.title)

  visit edit_event_path(@admin_event)
end

When("I change the General tier price to {string}") do |price|
  within("#ticket_tier_#{@priced_tier.id}") do
    fill_in "Price (USD)", with: price
    click_button "Update tier"
  end

  expect(@priced_tier.reload.price_cents).to eq(
    (BigDecimal(price) * 100).to_i
  )
end
