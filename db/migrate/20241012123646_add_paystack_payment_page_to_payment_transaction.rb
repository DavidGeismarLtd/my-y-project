class AddPaystackPaymentPageToPaymentTransaction < ActiveRecord::Migration[7.0]
  def change
    add_column :payment_transactions, :paystack_payment_page, :jsonb, default: {}
  end
end
