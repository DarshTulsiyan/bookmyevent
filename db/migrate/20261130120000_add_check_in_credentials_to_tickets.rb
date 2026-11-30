# Per-ticket check-in support.
#
# `tickets.checked_in_at` already exists (NULL = not yet admitted), so it is
# reused. This migration adds:
#   * qr_nonce         - random per-ticket value; the QR credential is an HMAC
#                        of it under a server-side key (never stored raw)
#   * qr_token_digest  - SHA-256 of the QR credential, used for lookups
#   * checked_in_by_id - the organizer who admitted the ticket
#
# Existing tickets are backfilled so every ticket has a stable credential.
class AddCheckInCredentialsToTickets < ActiveRecord::Migration[8.1]
  class MigrationTicket < ActiveRecord::Base
    self.table_name = "tickets"
  end

  def up
    add_column :tickets, :qr_nonce, :string
    add_column :tickets, :qr_token_digest, :string
    add_reference :tickets,
                  :checked_in_by,
                  foreign_key: { to_table: :users, on_delete: :nullify },
                  index: true

    MigrationTicket.reset_column_information
    MigrationTicket.where(qr_nonce: nil).find_each do |ticket|
      nonce, digest = TicketQrCredential.generate
      ticket.update_columns(qr_nonce: nonce, qr_token_digest: digest)
    end

    change_column_null :tickets, :qr_nonce, false
    change_column_null :tickets, :qr_token_digest, false

    add_index :tickets, :qr_nonce, unique: true
    add_index :tickets, :qr_token_digest, unique: true

    add_check_constraint :tickets,
                         "char_length(qr_token_digest) = 64",
                         name: "tickets_qr_token_digest_sha256"
    add_check_constraint :tickets,
                         "checked_in_by_id IS NULL OR checked_in_at IS NOT NULL",
                         name: "tickets_checked_in_by_requires_checked_in_at"
  end

  def down
    remove_check_constraint :tickets, name: "tickets_checked_in_by_requires_checked_in_at"
    remove_check_constraint :tickets, name: "tickets_qr_token_digest_sha256"
    remove_index :tickets, :qr_token_digest
    remove_index :tickets, :qr_nonce
    remove_reference :tickets, :checked_in_by, foreign_key: { to_table: :users }, index: true
    remove_column :tickets, :qr_token_digest
    remove_column :tickets, :qr_nonce
  end
end
