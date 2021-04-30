class AddSecondaryButtonStyles < ActiveRecord::Migration[6.0]
  def change
    add_column :app_styles, :btn_secondary_background_color, :string
    add_column :app_styles, :btn_secondary_text_color, :string
    rename_column :app_styles, :btn_background_color, :btn_primary_background_color
    rename_column :app_styles, :btn_text_color, :btn_primary_text_color
  end
end
