class AddPaymentProcessorToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :payment_processor, :string, default: 'stripe'
  end
end
