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
        invoice.update_columns(
          to_company_name: invoice.user.organization.name,
          to_contact_first_name: invoice.user.first_name,
          to_contact_last_name: invoice.user.last_name
        )
      else
        invoice.update_columns(
          to_first_name: invoice.user.first_name,
          to_last_name: invoice.user.last_name
        )
      end
    end

    BillingDetail.find_each do |billing_detail|
      if billing_detail.organization_id
        organization = Organization.find_by(id: billing_detail.organization_id)

        next unless organization
        
        if organization&.organization_owner
          billing_detail.update_columns(
            contact_first_name: organization.organization_owner.first_name,
            contact_last_name: organization.organization_owner.last_name
          )
        else 
          # log organization 
          Rails.logger.info("Organization #{billing_detail.organization_id} does not have an owner")
        end

        billing_detail.update_columns(
          company_name: organization.name
        )
      elsif billing_detail.user_id
        user = User.find_by(id: billing_detail.user_id)
        if user
          billing_detail.update_columns(
            contact_first_name: user.first_name,
            contact_last_name: user.last_name
          )
        end
      end
    end
  end
end
