class AddStripeCheckoutToBookings < ActiveRecord::Migration[8.1]
  def change
    add_column :bookings, :status,
              :string, null: false, default: "confirmed"

    add_column :bookings, :total_cents,
              :bigint, null: false, default: 0

    add_column :bookings, :currency,
              :string, null: false, default: "usd"

    add_column :bookings, :expires_at, :datetime
    add_column :bookings, :confirmed_at, :datetime

    add_column :bookings, :stripe_checkout_session_id, :string
    add_column :bookings, :stripe_payment_intent_id, :string

    add_index :bookings, [ :status, :expires_at ]

    add_index :bookings, :stripe_checkout_session_id,
              unique: true

    add_index :bookings, :stripe_payment_intent_id,
              unique: true

    add_check_constraint :bookings,
                        "status IN ('pending_payment', 'confirmed', 'cancelled', 'expired')",
                        name: "bookings_status_valid"

    add_check_constraint :bookings,
                        "total_cents >= 0",
                        name: "bookings_total_nonnegative"

    add_check_constraint :bookings,
                        "status <> 'pending_payment' OR expires_at IS NOT NULL",
                        name: "bookings_pending_requires_expiry"

    create_table :booking_items do |t|
      t.references :booking, null: false, foreign_key: true
      t.references :ticket_tier, null: false, foreign_key: true

      t.string :tier_name, null: false
      t.integer :quantity, null: false
      t.integer :unit_price_cents, null: false

      t.timestamps
    end

    add_index :booking_items,
              [ :booking_id, :ticket_tier_id ],
              unique: true

    add_check_constraint :booking_items,
                        "quantity > 0",
                        name: "booking_items_quantity_positive"

    add_check_constraint :booking_items,
                        "unit_price_cents >= 0",
                        name: "booking_items_price_nonnegative"

    create_table :stripe_webhook_events do |t|
      t.string :stripe_event_id, null: false
      t.string :event_type, null: false
      t.datetime :processed_at

      t.timestamps
    end

    add_index :stripe_webhook_events, :stripe_event_id,
              unique: true
  end
end
