class BookingItem < ApplicationRecord
  belongs_to :booking
  belongs_to :ticket_tier

  validates :tier_name, presence: true

  validates :quantity,
            numericality: {
              only_integer: true,
              greater_than: 0
            }

  validates :unit_price_cents,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0
            }

  validates :ticket_tier_id, uniqueness: { scope: :booking_id }

  validate :tier_belongs_to_booking_event

  def subtotal_cents
    quantity * unit_price_cents
  end

  private

  def tier_belongs_to_booking_event
    return unless booking && ticket_tier
    return if booking.event_id == ticket_tier.event_id

    errors.add(:ticket_tier, "must belong to the booking's event")
  end
end
