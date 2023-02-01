class AddShowFiltersOnHomePageToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :show_filters_on_homepage, :boolean, default: false
  end
end
