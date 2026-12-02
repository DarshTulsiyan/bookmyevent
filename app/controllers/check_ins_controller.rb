# Organizer check-in for one event: QR scanning, Ticket ID lookup and
# attendee search. Every action is limited to the organizer who owns the
# event; every admission goes through TicketCheckInService.
class CheckInsController < ApplicationController
  TICKET_LIST_LIMIT = 200
  SEARCH_LIMIT = 25
  MAX_QUERY_LENGTH = 100
  STATUS_POLL_LIMIT = 500
  # Re-send check-ins from slightly before the cursor so a check-in whose
  # transaction committed just after the previous poll is never missed.
  STATUS_POLL_OVERLAP = 5.seconds

  RESULT_HTTP_STATUS = {
    checked_in: :ok,
    already_checked_in: :conflict
  }.freeze

  rate_limit to: 120,
             within: 1.minute,
             only: %i[qr create],
             name: "check-in",
             by: -> { session[:user_id] || request.remote_ip },
             with: -> { head :too_many_requests }

  # The check-in page polls every few seconds; allow a few open tabs.
  rate_limit to: 60,
             within: 1.minute,
             only: :status,
             name: "check-in-status",
             by: -> { session[:user_id] || request.remote_ip },
             with: -> { head :too_many_requests }

  rate_limit to: 60,
             within: 1.minute,
             only: :search,
             name: "check-in-search",
             by: -> { session[:user_id] || request.remote_ip },
             with: -> { head :too_many_requests }

  before_action :organizer_only
  before_action :set_event

  def show
    @stats = attendance_stats
    @status_cursor = Time.current
    @tickets = event_tickets.includes(:ticket_tier, booking: :user)
                            .order(:id)
                            .limit(TICKET_LIST_LIMIT)
  end

  # Polled by the check-in page so every organizer device sees check-ins made
  # elsewhere. Returns event totals plus the ids of tickets (this event only)
  # checked in since the cursor the page last received.
  def status
    cursor = Time.current
    since = parse_cursor(params[:since])

    ids = if since
      event_tickets.where(checked_in_at: (since - STATUS_POLL_OVERLAP)..)
                   .order(:checked_in_at)
                   .limit(STATUS_POLL_LIMIT)
                   .pluck(:id)
    else
      []
    end

    response.headers["Cache-Control"] = "no-store"
    render json: {
      stats: attendance_stats,
      checked_in_ticket_ids: ids,
      cursor: cursor.iso8601(6)
    }
  end

  # POST, JSON-free: returns the rendered result panel for the scanner.
  def qr
    ticket = Ticket.find_by_qr_credential(params[:qr_token])
    result = if ticket
      TicketCheckInService.call(ticket: ticket, organizer: current_user, event: @event)
    else
      TicketCheckInService::Result.new(status: :invalid_ticket)
    end

    render partial: "check_ins/result",
           locals: { result: result, event: @event, stats: attendance_stats, scanner: true },
           status: RESULT_HTTP_STATUS.fetch(result.status, :unprocessable_content)
  end

  def ticket
    @ticket = find_event_ticket(params[:ticket_id])
    return head :not_found unless @ticket

    @result = flash_result
  end

  # Manual check-in (Ticket ID page and attendee search results).
  def create
    ticket = find_event_ticket(params[:ticket_id])
    return head :not_found unless ticket

    result = TicketCheckInService.call(ticket: ticket, organizer: current_user, event: @event)
    flash[:check_in] = { "status" => result.status.to_s, "ticket_id" => ticket.id }

    redirect_to after_check_in_path(ticket), status: :see_other
  end

  def search
    @query = params[:q].to_s.strip.first(MAX_QUERY_LENGTH)
    @result = flash_result
    return if @query.blank?

    if Ticket.id_from_ticket_code(@query)
      ticket = find_event_ticket(@query)
      return redirect_to event_check_in_ticket_path(@event, ticket.id), status: :see_other if ticket

      @ticket_not_found = true
      return
    end

    if @query.length < 2
      @query_too_short = true
      return
    end

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@query.downcase)}%"
    bookings = @event.bookings
                     .confirmed
                     .joins(:user)
                     .where("LOWER(users.name) LIKE :q OR LOWER(users.email) LIKE :q", q: pattern)
                     .order("users.name ASC", :id)
                     .limit(SEARCH_LIMIT)
                     .preload(:user, tickets: :ticket_tier)
                     .to_a

    @results = bookings.group_by(&:user)
  end

  private

  def set_event
    @event = Event.find_by(id: params[:event_id], organizer_id: current_user.id)
    head :not_found unless @event
  end

  # Confirmed tickets for this event only.
  def event_tickets
    Ticket.joins(:booking).where(bookings: { event_id: @event.id, status: "confirmed" })
  end

  # Any ticket for this event (so a cancelled one can be shown as not valid).
  # Tickets for other events are never found here.
  def find_event_ticket(code)
    id = Ticket.id_from_ticket_code(code)
    return unless id

    Ticket.joins(:booking)
          .where(bookings: { event_id: @event.id })
          .includes(:ticket_tier, booking: :user)
          .find_by(id: id)
  end

  def attendance_stats
    checked_in, total = event_tickets.pick(
      Arel.sql("COUNT(tickets.checked_in_at)"),
      Arel.sql("COUNT(*)")
    )

    { checked_in: checked_in, total: total, remaining: total - checked_in }
  end

  # ISO 8601 timestamp from a previous response; anything else is ignored.
  # Never later than now, and never more than a day back.
  def parse_cursor(value)
    return unless value.is_a?(String) && value.length <= 40

    Time.iso8601(value).clamp(1.day.ago, Time.current)
  rescue ArgumentError
    nil
  end

  def flash_result
    data = flash[:check_in]
    return unless data.is_a?(Hash)

    status = TicketCheckInService::STATUSES.find { |name| name.to_s == data["status"].to_s }
    return unless status

    TicketCheckInService::Result.new(status: status, ticket: find_event_ticket(data["ticket_id"].to_s))
  end

  # Built server-side; only a bounded search query is taken from the request.
  def after_check_in_path(ticket)
    query = params[:q].to_s.strip.first(MAX_QUERY_LENGTH)

    if params[:return_to] == "search" && query.present?
      event_check_in_search_path(@event, q: query)
    else
      event_check_in_ticket_path(@event, ticket.id)
    end
  end
end
