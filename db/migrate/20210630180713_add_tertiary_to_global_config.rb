class AddTertiaryToGlobalConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :app_styles, :btn_tertiary_background_color, :string, default: '#E61C1A'
    add_column :app_styles, :btn_tertiary_text_color, :string, default: '#FFFFFF'
  end
end
