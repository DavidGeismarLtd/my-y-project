class AddRiseupPageOnlyToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :riseup_page_only, :boolean, default: false, null: false
  end
end
