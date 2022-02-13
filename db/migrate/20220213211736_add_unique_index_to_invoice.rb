class AddUniqueIndexToInvoice < ActiveRecord::Migration[6.1]
  def change
    remove_index :invoices, [:payment_transaction_id]
    add_index :invoices, [:payment_transaction_id], unique: true
  end
end
