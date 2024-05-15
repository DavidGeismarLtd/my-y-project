class AddSubscriptionIdToInvoices < ActiveRecord::Migration[7.0]
  def change
    add_reference :invoices, :subscription, null: true, foreign_key: true
  end
end
