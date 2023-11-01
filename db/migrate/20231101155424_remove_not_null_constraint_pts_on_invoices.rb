class RemoveNotNullConstraintPtsOnInvoices < ActiveRecord::Migration[7.0]
  def change
    # remove not nil constraint on payment_transaction_id for invoices
    change_column_null :invoices, :payment_transaction_id, true
  end
end
