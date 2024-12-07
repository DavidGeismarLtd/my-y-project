class RemoveNotNullConstraintForPaymentTransactioNIdOnSubscriptions < ActiveRecord::Migration[7.0]
  def change
    change_column_null :subscriptions, :payment_transaction_id, true
  end
end
