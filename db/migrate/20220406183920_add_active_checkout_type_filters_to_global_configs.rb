class AddActiveCheckoutTypeFiltersToGlobalConfigs < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :active_checkout_types_filter, :boolean, default: true
  end
end
