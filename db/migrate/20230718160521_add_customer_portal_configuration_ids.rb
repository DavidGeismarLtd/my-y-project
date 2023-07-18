class AddCustomerPortalConfigurationIds < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :individual_stripe_customer_portal_configuration_id, :string
    add_column :accounts, :organization_organization_customer_portal_configuration_id, :string
  end
end
