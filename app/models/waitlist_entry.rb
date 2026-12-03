class WaitlistEntry < ApplicationRecord
  belongs_to :user
  belongs_to :event
  belongs_to :ticket_tier
  belongs_to :booking, optional: true  # set when a pending_payment seat is held

  enum :status, {
    waiting:   0,
    notified:  1,  # seat reserved, pending_payment booking created
    converted: 2,  # payment confirmed, ticket issued
    abandoned: 3   # left queue manually or reservation expired
  }, validate: true

  # Prevent a user from holding more than one active slot per tier
  validates :user_id,
            uniqueness: {
              scope: :ticket_tier_id,
              conditions: -> { where(status: [ 0, 1 ]) },
              message: "is already on the waitlist for this tier"
            }

  validate :tier_belongs_to_event

  scope :waiting_fifo, -> { waiting.order(:created_at) }

  private

  def tier_belongs_to_event
    return unless ticket_tier && event
    return if ticket_tier.event_id == event_id

    errors.add(:ticket_tier, "must belong to the waitlist event")
  end
end
