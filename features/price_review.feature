Feature: Admin review of revised ticket prices
  Organizers withdraw unbooked events before changing reviewed prices.

  Scenario: Organizer changes a price and obtains approval again
    Given an admin account exists
    And an approved unbooked event with a priced tier exists
    When the event owner logs in and opens the event editor
    Then the pricing controls are locked
    When I withdraw the event for pricing changes
    And I change the General tier price to "25.99"
    And the organizer submits the document "updated-permit.pdf"
    Then the pricing controls are locked
    When I log out of my account
    And the admin logs in
    And the admin opens the pending events page
    And the admin opens the details for "Pricing Review Concert"
    Then the event page should show "$25.99 USD"
    When the admin publishes the event
    And I log out of my account
    And I open the public events listing
    Then the public listing should include "Pricing Review Concert"