class AddAutoSyncToAccounts < ActiveRecord::Migration[6.1]
  def change
    add_column :accounts, :auto_sync, :boolean, default: false
  end
end
