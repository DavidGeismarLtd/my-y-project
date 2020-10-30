class ChangeColumnNullInvoiceUserIdTrue < ActiveRecord::Migration[6.0]
  def change
    change_column_null(:invoices, :user_id, true)
  end
end
