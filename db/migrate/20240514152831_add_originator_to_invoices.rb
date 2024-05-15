class AddOriginatorToInvoices < ActiveRecord::Migration[7.0]
  def up
    add_column :invoices, :originator_type, :string
    add_column :invoices, :originator_id, :bigint
    add_index :invoices, [:originator_id, :originator_type], unique: true, where: "originator_type IN ('PaymentTransaction', 'Quote')"



    # Assuming that the Invoice model is already loaded and accessible
    Invoice.reset_column_information

    # Populate existing data
    Invoice.find_each do |invoice|
      if invoice.payment_transaction_id.present?
        invoice.update_columns(originator_type: 'PaymentTransaction', originator_id: invoice.payment_transaction_id)
      elsif invoice.subscription_id.present?
        invoice.update_columns(originator_type: 'Subscription', originator_id: invoice.subscription_id)
      elsif invoice.quote_id.present?
        invoice.update_columns(originator_type: 'Quote', originator_id: invoice.quote_id)
      end
    end

    add_index :invoices, [:originator_type, :originator_id] # Index for performance
  end

  def down
    remove_index :invoices, [:originator_type, :originator_id]
    remove_column :invoices, :originator_type
    remove_column :invoices, :originator_id
  end
end
