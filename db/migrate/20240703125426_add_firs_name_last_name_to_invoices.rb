class AddFirsNameLastNameToInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :to_first_name, :string
    add_column :invoices, :to_last_name, :string
    add_column :invoices, :to_company_name, :string
    add_column :invoices, :to_contact_first_name, :string
    add_column :invoices, :to_contact_last_name, :string
    add_column :billing_details, :first_name, :string
    add_column :billing_details, :last_name, :string
    add_column :billing_details, :contact_first_name, :string
    add_column :billing_details, :contact_last_name, :string
    Invoice.find_each do |invoice|
      if invoice.user.is_a?(OrganizationOwner)
        invoice.to_company_name = invoice.user.organization.name
        invoice.to_contact_first_name = invoice.user.first_name
        invoice.to_contact_last_name = invoice.user.last_name
      else
        invoice.to_first_name = invoice.user.first_name
        invoice.to_last_name = invoice.user.last_name
      end
      invoice.save(validate: false)
    end

    BillingDetail.find_each do |billing_detail|
      if billing_detail.organization
        if billing_detail.organization.organization_owner
          billing_detail.contact_first_name = billing_detail.organization.organization_owner.first_name
          billing_detail.contact_last_name = billing_detail.organization.organization_owner.last_name
        else 
          # log organization 
          Rails.logger.info("Organization #{billing_detail.organization.id} does not have an owner")
        end
        billing_detail.company_name = billing_detail.organization.name
      elsif billing_detail.user
        billing_detail.contact_first_name = billing_detail.user.first_name
        billing_detail.contact_last_name = billing_detail.user.last_name
      end
      billing_detail.save(validate: false)
    end
  end
end
