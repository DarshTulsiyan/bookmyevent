class CreateWaitlistEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :waitlist_entries do |t|
      t.references :user,        null: false, foreign_key: true
      t.references :event,       null: false, foreign_key: true
      t.references :ticket_tier, null: false, foreign_key: true
      # Optional: set when a pending_payment booking is reserved for this entry
      t.references :booking,     foreign_key: true

      # 0=waiting, 1=notified (reserved, awaiting payment),
      # 2=converted (paid), 3=abandoned
      t.integer    :status,      null: false, default: 0

      t.timestamps
    end

    # One active waitlist spot per user per tier (waiting OR notified)
    add_index :waitlist_entries,
              [ :user_id, :ticket_tier_id ],
              unique: true,
              where: "status IN (0, 1)",
              name: "index_waitlist_entries_one_active_per_user_tier"

    # Fast FIFO lookup of waiting entries
    add_index :waitlist_entries,
              [ :ticket_tier_id, :created_at ],
              where: "status = 0",
              name: "index_waitlist_entries_waiting_by_tier"

    add_check_constraint :waitlist_entries,
                         "status IN (0, 1, 2, 3)",
                         name: "waitlist_entries_status_valid"
  end
end
