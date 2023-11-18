class AddInvoiceToOrganizationCredits < ActiveRecord::Migration[7.0]
  def change
    add_reference :organization_credits, :invoice, foreign_key: true, null: true
    add_reference :registrations, :invoice, foreign_key: true, null: true
  end
end
