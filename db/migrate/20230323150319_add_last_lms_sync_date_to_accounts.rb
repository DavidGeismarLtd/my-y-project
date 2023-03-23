class AddLastLmsSyncDateToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :last_lms_sync_date, :datetime
  end
end
