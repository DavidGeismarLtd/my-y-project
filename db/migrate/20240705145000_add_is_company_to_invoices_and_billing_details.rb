class AddIsCompanyToInvoicesAndBillingDetails < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :billable_kind, :string, default: 'individual'
    add_column :billing_details, :billable_kind, :string, default: 'individual'
  end
end
