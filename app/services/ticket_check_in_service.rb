# The single place where a ticket is admitted. QR scans, Ticket ID lookups and
# attendee-search check-ins all call this, so the rules cannot diverge.
#
#   TicketCheckInService.call(ticket: ticket, organizer: current_user, event: event)
#
# The write is one conditional UPDATE:
#
#   UPDATE tickets SET checked_in_at = now, checked_in_by_id = organizer
#   WHERE id = ticket AND checked_in_at IS NULL
#     AND booking is confirmed, for this event, which is approved and owned
#         by this organizer
#
# PostgreSQL row locking makes a concurrent second UPDATE wait, re-check the
# WHERE clause after the first commits, and match zero rows. Exactly one
# request wins; the others are reported as already checked in.
class TicketCheckInService
  STATUSES = %i[
    checked_in
    already_checked_in
    invalid_ticket
    wrong_event
    not_valid
    unauthorized
  ].freeze

  class Result
    attr_reader :status, :ticket

    def initialize(status:, ticket: nil)
      raise ArgumentError, "unknown status #{status.inspect}" unless STATUSES.include?(status)

      @status = status
      @ticket = ticket
    end

    def success?
      status == :checked_in
    end

    def checked_in_at
      ticket&.checked_in_at
    end

    # [checked_in, total] for the ticket's booking; one query, memoized.
    def booking_attendance
      return unless ticket

      @booking_attendance ||= Ticket.where(booking_id: ticket.booking_id)
                                    .pick(Arel.sql("COUNT(checked_in_at)"), Arel.sql("COUNT(*)"))
    end
  end

  def self.call(...)
    new(...).call
  end

  def initialize(ticket:, organizer:, event:, now: Time.current)
    @ticket = ticket
    @organizer = organizer
    @event = event
    @now = now
  end

  def call
    return result(:unauthorized) unless organizer_for_event?
    return result(:invalid_ticket) unless @ticket&.persisted?

    booking = @ticket.booking
    return result(:wrong_event) unless booking.event_id == @event.id && @ticket.ticket_tier.event_id == @event.id
    return result(:not_valid) unless booking.confirmed? && @event.approved?

    updated = Ticket.where(id: @ticket.id, checked_in_at: nil)
                    .where(booking_id: admissible_bookings.select(:id))
                    .update_all(
                      checked_in_at: @now,
                      checked_in_by_id: @organizer.id,
                      updated_at: @now
                    )

    @ticket.reload

    if updated == 1
      result(:checked_in)
    elsif @ticket.checked_in?
      result(:already_checked_in)
    else
      # Booking or event changed between the checks above and the write.
      result(:not_valid)
    end
  end

  private

  def organizer_for_event?
    @organizer.present? &&
      @event.present? &&
      !@organizer.suspended? &&
      @organizer.can_access_role_view?(:organizer) &&
      @event.organizer_id == @organizer.id
  end

  # Re-validated inside the UPDATE so authorization and validity are checked
  # atomically with the write, not just before it.
  def admissible_bookings
    Booking.confirmed.where(
      event_id: Event.approved.where(id: @event.id, organizer_id: @organizer.id).select(:id)
    )
  end

  # Tickets from other events (or seen by an unauthorized caller) are never
  # attached to the result, so nothing about them can reach the UI.
  def result(status)
    disclose = @ticket&.persisted? && %i[checked_in already_checked_in not_valid].include?(status)
    Result.new(status: status, ticket: (@ticket if disclose))
  end
end
