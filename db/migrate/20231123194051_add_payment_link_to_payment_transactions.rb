class AddPaymentLinkToPaymentTransactions < ActiveRecord::Migration[7.0]
  def change
    add_reference :payment_transactions, :payment_link, null: true, foreign_key: true
  end
end
