Feature: Attendee books tickets
  Attendees can book multiple seats across tiers and see individual Ticket IDs.

  Scenario: Book multiple tiers and view tickets
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    When I book 2 General tickets and 1 VIP ticket
    Then I should see my three tickets grouped under one booking
    And the concert should have sold 2 General tickets and 1 VIP ticket

  Scenario: Capacity changes before the booking is submitted
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    And I am choosing concert tickets
    And another attendee books all General tickets
    When I submit my concert ticket selection
    Then I should see a sold-out booking error
    And I should have no bookings

  Scenario: Attendee cancels a pending checkout
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    And I have a pending booking for 2 General tickets
    When I visit my booking page
    And I cancel my checkout
    Then my booking should be cancelled
    And the General tickets should be available again
    And I should see a checkout cancellation confirmation


  Scenario: Attendee cannot cancel a confirmed booking
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    And I have a confirmed booking for 2 General tickets
    When I visit my booking page
    Then I should not see the cancel checkout button
    And my booking should remain confirmed


  Scenario: Attendee cancels a booking with an already expired Stripe session
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    And I have a pending booking for 2 General tickets
    And the Stripe session is already expired
    When I process the checkout cancellation
    Then my booking should be cancelled
    And the General tickets should be available again


  Scenario: Cancelling one booking preserves another attendee's reservation
    Given an approved concert has General and VIP tickets
    And I am logged in to my attendee account
    And I have a pending booking for 2 General tickets
    And another attendee reserves 1 General ticket
    When I visit my booking page
    And I cancel my checkout
    Then my booking should be cancelled
    And 1 General ticket should remain reserved
    And 2 General tickets should be available

  Scenario: Organizer views confirmed sales on the dashboard
    Given an approved concert has General and VIP tickets
    And I am logged in to my organizer account
    And 2 General tickets and 1 VIP ticket have been sold
    When I visit the organizer dashboard
    Then I should see 3 tickets sold
    And I should see $50.00 in confirmed revenue
    And I should see sales for each ticket tier

  Scenario: Organizer sees pending bookings as reserved seats
    Given an approved concert has General and VIP tickets
    And I am logged in to my organizer account
    And another attendee has a pending booking for 2 General tickets
    When I visit the organizer dashboard
    Then I should see 2 reserved seats
    And I should see $0.00 in confirmed revenue
    And I should see 0 tickets sold

  Scenario: Organizer cannot see another organizer's sales
    Given another organizer has an approved concert with ticket sales
    And I am logged in to my organizer account
    When I visit the organizer dashboard
    Then I should not see the other organizer's concert
    And I should not see the other organizer's revenue
