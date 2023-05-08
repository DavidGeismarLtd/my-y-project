class AddPaymentTransactionToSubscription < ActiveRecord::Migration[7.0]
  def change
    add_reference :subscriptions, :payment_transaction, foreign_key: true

  end
end
