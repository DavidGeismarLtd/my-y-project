class AddRiseupCustomHeadersOnlyToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :riseup_custom_headers_status, :string, default: "no_custom_header"
  end
end
