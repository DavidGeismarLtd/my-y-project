class AddPolymorphicBillableToInvoices< ActiveRecord::Migration[7.0]
  def change
    add_reference :invoices, :billable, polymorphic: true, null: true
    remove_reference :invoices, :organization, index: true, foreign_key: true
  end
end
