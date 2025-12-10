class FixNotNullConstraintsForGlobalConfig < ActiveRecord::Migration[7.0]
  def change
     # Add NOT NULL constraints and ensure a default value is set
     change_column_null :global_configs, :maintenance_mode, false, false
     change_column_default :global_configs, :maintenance_mode, false

     change_column_null :global_configs, :send_customer_confirmation_email, false, false
     change_column_default :global_configs, :send_customer_confirmation_email, false

     change_column_null :global_configs, :active_languages_filter, false, false
     change_column_default :global_configs, :active_languages_filter, false

     change_column_null :global_configs, :active_skills_filter, false, false
     change_column_default :global_configs, :active_skills_filter, false

     change_column_null :global_configs, :active_checkout_types_filter, false, false
     change_column_default :global_configs, :active_checkout_types_filter, false

     change_column_null :global_configs, :active_fundings_filter, false, false
     change_column_default :global_configs, :active_fundings_filter, false

     change_column_null :global_configs, :show_filters_on_homepage, false, false
     change_column_default :global_configs, :show_filters_on_homepage, false

     change_column_null :global_configs, :enable_search, false, false
     change_column_default :global_configs, :enable_search, false

     change_column_null :global_configs, :stripe_invoicing, false, false
     change_column_default :global_configs, :stripe_invoicing, false

     change_column_null :global_configs, :activate_authors_module, false, false
     change_column_default :global_configs, :activate_authors_module, false

     change_column_null :global_configs, :enable_sign_ups, false, false
     change_column_default :global_configs, :enable_sign_ups, false

     change_column_null :global_configs, :show_enterprise_banner, false, false
     change_column_default :global_configs, :show_enterprise_banner, false

     change_column_null :global_configs, :billing_details_send_invoice_after_checkout, false, false
     change_column_default :global_configs, :billing_details_send_invoice_after_checkout, false

     change_column_null :global_configs, :stripe_tax, false, false
     change_column_default :global_configs, :stripe_tax, false

     change_column_null :global_configs, :active_google_login, false, false
     change_column_default :global_configs, :active_google_login, false

     change_column_null :global_configs, :active_facebook_login, false, false
     change_column_default :global_configs, :active_facebook_login, false
  end
end
