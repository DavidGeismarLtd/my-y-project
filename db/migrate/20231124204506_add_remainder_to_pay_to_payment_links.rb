class AddRemainderToPayToPaymentLinks < ActiveRecord::Migration[7.0]
  def change
    add_column :payment_links, :remainder_to_pay_cents, :integer, null: true
  end
end
