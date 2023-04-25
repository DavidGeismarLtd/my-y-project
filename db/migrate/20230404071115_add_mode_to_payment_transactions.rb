class AddModeToPaymentTransactions < ActiveRecord::Migration[7.0]
  def change
    add_column :payment_transactions, :mode, :string
  end
end
