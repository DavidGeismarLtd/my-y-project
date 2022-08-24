class AddPaymentModeToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :stripe_payment_mode, :string, default: 'test'
  end
end
