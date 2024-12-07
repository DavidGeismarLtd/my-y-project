class DropSubscriptionIdFromInvoice < ActiveRecord::Migration[7.0]
  def change
    remove_column :invoices, :subscription_id, :bigint
  end
end
