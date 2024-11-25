class AddPurchaseOrderNumberToInvocies < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :purchase_order_number, :string
    add_column :quotes, :purchase_order_number, :string
    add_column :quotes, :accepted_at, :datetime
    add_column :quotes, :canceled_at, :datetime
  end
end
