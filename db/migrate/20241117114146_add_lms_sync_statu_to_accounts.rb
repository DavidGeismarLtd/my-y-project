class AddLmsSyncStatuToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :lms_sync_status, :string, default: 'never_synced'
  end
end
