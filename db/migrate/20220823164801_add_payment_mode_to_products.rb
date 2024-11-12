class AddPaymentModeToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :payment_mode, :string, default: 'test'
  end
end
