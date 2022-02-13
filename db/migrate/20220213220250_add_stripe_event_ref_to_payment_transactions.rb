class AddStripeEventRefToPaymentTransactions < ActiveRecord::Migration[6.1]
  def change
    add_reference :payment_transactions, :stripe_event, index: { unique: true }
  end
end
