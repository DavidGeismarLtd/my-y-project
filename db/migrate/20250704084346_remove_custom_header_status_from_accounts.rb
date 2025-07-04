class RemoveCustomHeaderStatusFromAccounts < ActiveRecord::Migration[7.0]
  def change
    remove_column :accounts, :riseup_custom_headers_status, :string, null: false, default: 'no_custom_header'
  end
end
