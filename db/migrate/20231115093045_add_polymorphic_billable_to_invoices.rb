class AddPolymorphicBillableToInvoices< ActiveRecord::Migration[7.0]
  def change
    add_reference :invoices, :billable, polymorphic: true, null: true
    
    Invoice.find_each do |invoice|
      invoice.billable = Organization.find_by(id: invoice.organization_id) || User.find_by(id: invoice.user_id)
      invoice.save!
    end
    remove_reference :invoices, :organization, index: true, foreign_key: true
  end
end
