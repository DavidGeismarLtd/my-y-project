class AddDetailsToPaymentTransactions < ActiveRecord::Migration[6.1]
  def change
    add_monetize :payment_transactions, :total_without_tax
    add_monetize :payment_transactions, :total_discount
    add_monetize :payment_transactions, :total_tax
    rename_column :payment_transactions, :amount, :total_with_tax_cents
  end
end
