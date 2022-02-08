class AddPaymentTransactionsToInvoices < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :payment_transaction, index: true
  end
end
