Feature: Waitlist for sold-out ticket tiers

  Background:
    Given an approved event "Summer Fest" with a free tier "VIP" (capacity 1)
    And attendee A has booked the only VIP ticket
    And the VIP tier is sold out

  Scenario: Attendee joins the waitlist for a sold-out tier
    Given I am logged in as attendee B
    When I join the waitlist for VIP
    Then I should see "On waitlist" on the event page
    And a waitlist entry should exist for me

  Scenario: Waitlisted attendee is auto-promoted when a seat opens (free tier)
    Given I am logged in as attendee B
    And I am on the waitlist for VIP
    When attendee A cancels their VIP ticket
    Then I should have a confirmed VIP ticket
    And my waitlist entry should be converted

  Scenario: Attendee leaves the waitlist
    Given I am logged in as attendee B
    And I am on the waitlist for VIP
    When I leave the waitlist for VIP
    Then I should no longer be on the waitlist
    And my waitlist entry should be abandoned

  Scenario: Second cancellation promotes the next person in queue
    Given attendee B and attendee C are both on the waitlist in that order
    And attendee A books a second ticket (capacity now 2)
    When attendee A cancels both tickets one by one
    Then attendee B should have a confirmed ticket
    And attendee C should have a confirmed ticket
