class AddOnlyB2BToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :only_b2b, :boolean, default: false, null: false
  end
end
