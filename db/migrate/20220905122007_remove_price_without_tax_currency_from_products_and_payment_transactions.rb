class RemovePriceWithoutTaxCurrencyFromProductsAndPaymentTransactions < ActiveRecord::Migration[6.1]
  def change
    remove_column :products, :price_without_tax_currency
    remove_column :payment_transactions, :total_discount_currency
    remove_column :payment_transactions, :total_tax_currency
    remove_column :payment_transactions, :total_with_tax_and_discount_currency
    remove_column :payment_transactions, :total_without_tax_currency



  end
end
