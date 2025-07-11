class AddB2bOnlyToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :b2b_only, :boolean, default: false, null: false
  end
end
