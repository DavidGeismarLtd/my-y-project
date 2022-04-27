class AllowNilStripePaymentIntent < ActiveRecord::Migration[6.1]
  def change
    change_column_null :payment_transactions, :stripe_payment_intent, true
  end
end
