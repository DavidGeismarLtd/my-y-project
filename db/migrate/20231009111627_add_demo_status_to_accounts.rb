class AddDemoStatusToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :demo_status, :boolean, default: false
  end
end
