class AddCheckoutCustomFieldsConfigurationToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column  :accounts, :stripe_checkout_custom_fields_indidividual_configuration, :jsonb, default: {}
    add_column  :accounts, :stripe_checkout_custom_fields_company_configuration, :jsonb, default: {}
  end
end
