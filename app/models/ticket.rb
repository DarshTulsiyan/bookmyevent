class Ticket < ApplicationRecord
  belongs_to :booking
  belongs_to :ticket_tier
  belongs_to :checked_in_by,
             class_name: "User",
             optional: true

  has_one :user, through: :booking

  before_validation :assign_qr_credential, on: :create

  validate :ticket_tier_belongs_to_booking_event

  scope :active, -> { where(cancelled_at: nil) }

  after_update_commit :broadcast_cancelled_state, if: :saved_change_to_cancelled_at?

  def broadcast_cancelled_state
    return unless cancelled?

    broadcast_replace_to(
      "user_#{booking.user_id}_tickets",
      target:  "ticket_row_#{id}",
      partial: "tickets/ticket_row",
      locals:  { ticket: self, booking: booking, event: booking.event, upcoming: booking.event.starts_at.future? }
    )
  end

  # Accepts "#00042", "00042", "42", "T42" or "TKT-42" (any case).
  TICKET_CODE_PATTERN = /\A\s*(?:#|tkt-?|t)?\s*(\d{1,18})\s*\z/i

  def self.id_from_ticket_code(value)
    match = TICKET_CODE_PATTERN.match(value.to_s)
    return unless match

    id = match[1].to_i
    id if id.positive?
  end

  def self.find_by_qr_credential(value)
    digest = TicketQrCredential.digest_for_scan(value)
    digest && find_by(qr_token_digest: digest)
  end

  def ticket_code
    format("#%05d", id)
  end

  # Raw credential encoded in this ticket's QR. Derived, never stored.
  def qr_credential
    TicketQrCredential.credential_for(qr_nonce)
  end

  def checked_in?
    checked_in_at.present?
  end

  def cancelled?
    cancelled_at.present?
  end

  def cancellable?
    !cancelled? &&
      !checked_in? &&
      booking.confirmed? &&
      booking.event.starts_at.future?
  end

  private

  def assign_qr_credential
    return if qr_nonce.present?

    self.qr_nonce, self.qr_token_digest = TicketQrCredential.generate
  end

  def ticket_tier_belongs_to_booking_event
    return unless booking && ticket_tier
    return if booking.event_id == ticket_tier.event_id

    errors.add(:ticket_tier, "must belong to the booking's event")
  end
end
