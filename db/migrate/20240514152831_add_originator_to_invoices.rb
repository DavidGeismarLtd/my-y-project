class AddOriginatorToInvoices < ActiveRecord::Migration[7.0]
  def up
    add_column :invoices, :originator_type, :string
    add_column :invoices, :originator_id, :bigint
    add_index :invoices, [:originator_id, :originator_type], unique: true, where: "originator_type IN ('PaymentTransaction', 'Quote')"
    add_index :invoices, [:originator_type, :originator_id] # Index for performance
  end

  def down
    remove_index :invoices, [:originator_type, :originator_id]
    remove_column :invoices, :originator_type
    remove_column :invoices, :originator_id
  end
end
