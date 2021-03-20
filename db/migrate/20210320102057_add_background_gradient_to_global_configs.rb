class AddBackgroundGradientToGlobalConfigs < ActiveRecord::Migration[6.0]
  def change
    remove_column :global_configs, :button_color, :string
    add_column :global_configs, :brand_color, :string
    add_column :global_configs, :background_gradient_start, :string
    add_column :global_configs, :background_gradient_end, :string
  end
end
