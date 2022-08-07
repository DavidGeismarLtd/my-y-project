class AddStripeCheckoutIdToPaymentTransactions < ActiveRecord::Migration[6.1]
  def change
    add_column :payment_transactions, :stripe_checkout_session_id, :string
    add_index(:payment_transactions, :stripe_checkout_session_id)
  end
end
