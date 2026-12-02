Feature: Attendee cancels a ticket

  Background:
    Given an approved event "Winter Gala" with a free tier "General" (capacity 5)
    And I am logged in as an attendee

  Scenario: Cancel a free ticket successfully
    Given I have a confirmed booking with 1 General ticket
    When I cancel ticket #1
    Then the ticket should be cancelled
    And the General tier should have 1 more seat available
    And I should see a cancellation confirmation

  Scenario: Cannot cancel a checked-in ticket
    Given I have a confirmed booking with 1 General ticket
    And the ticket has been checked in
    When I try to cancel ticket #1
    Then I should see an error "already been used for entry"
    And the ticket should not be cancelled

  Scenario: Cannot cancel a ticket for a past event
    Given the event has already started
    And I have a confirmed booking with 1 General ticket
    When I try to cancel ticket #1
    Then I should see an error "already started"
    And the ticket should not be cancelled

  Scenario: Last ticket cancellation also cancels the booking
    Given I have a confirmed booking with 1 General ticket
    When I cancel ticket #1
    Then the booking should be cancelled
