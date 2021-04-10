class AddColorConfigsFields < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :btn_background_color, :string
    add_column :global_configs, :btn_text_color, :string
    add_column :global_configs, :base_text_color, :string
  end
end
