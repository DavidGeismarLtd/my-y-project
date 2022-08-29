class AddTotalWithTaxAndDiscountToPaymentTransactionsAndInvoices < ActiveRecord::Migration[6.1]
  def change
    add_monetize :payment_transactions, :total_with_tax_and_discount
    add_monetize :invoices, :total_with_tax_and_discount
  end
end
