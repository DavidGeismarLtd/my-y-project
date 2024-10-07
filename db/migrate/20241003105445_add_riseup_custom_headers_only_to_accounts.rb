class AddRiseupCustomHeadersOnlyToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :riseup_custom_headers_only, :boolean, default: false, null: false
  end
end
