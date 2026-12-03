class AddCancelledAtToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :cancelled_at, :datetime
  end
end
