class AddStripeTaxToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :stripe_tax, :boolean, default: false
  end
end
