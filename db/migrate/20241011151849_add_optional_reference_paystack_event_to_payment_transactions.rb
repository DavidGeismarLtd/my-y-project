class AddOptionalReferencePaystackEventToPaymentTransactions < ActiveRecord::Migration[7.0]
  def change
    #  index_payment_transactions_on_stripe_checkout_session_id  (stripe_checkout_session_id)
    #  index_payment_transactions_on_stripe_event_id             (stripe_event_id) UNIQUE
    add_reference :payment_transactions, :paystack_event, foreign_key: true
    add_column :payment_transactions, :paystack_data, :jsonb
  end
end
