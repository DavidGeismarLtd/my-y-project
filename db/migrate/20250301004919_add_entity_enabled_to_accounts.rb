class AddEntityEnabledToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :entity_enabled, :boolean, default: false
  end
end
