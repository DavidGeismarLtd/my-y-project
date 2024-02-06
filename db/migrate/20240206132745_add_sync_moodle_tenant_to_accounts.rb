class AddSyncMoodleTenantToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :sync_moodle_tenant, :boolean, default: false
  end
end
