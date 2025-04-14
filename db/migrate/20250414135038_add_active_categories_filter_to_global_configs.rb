class AddActiveCategoriesFilterToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :active_categories_filter, :boolean, default: false, null: false
  end
end
