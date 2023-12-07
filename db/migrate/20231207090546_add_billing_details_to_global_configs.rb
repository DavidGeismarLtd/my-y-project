class AddBillingDetailsToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :billing_details_company_name, :string
    add_column :global_configs, :billing_details_company_number, :string
    add_column :global_configs, :billing_details_line_1, :string
    add_column :global_configs, :billing_details_line_2, :string
    add_column :global_configs, :billing_details_city, :string
    add_column :global_configs, :billing_details_zip_code, :string
    add_column :global_configs, :billing_details_country, :string
    add_column :global_configs, :billing_details_email, :string
    add_column :global_configs, :billing_details_tax_number, :string
    add_column :global_configs, :billing_details_invoice_prefix, :string
    add_column :global_configs, :billing_details_send_invoice_after_checkout, :boolean, default: false
    add_column :global_configs, :billing_details_current_increment, :integer, default: 0
  end
end
