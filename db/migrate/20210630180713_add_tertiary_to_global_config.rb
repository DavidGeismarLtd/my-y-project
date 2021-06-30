class AddTertiaryToGlobalConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :app_styles, :btn_tertiary_background_color, :string, default: '#FFFAFC'
    add_column :app_styles, :btn_tertiary_text_color, :string, default: '#140027'
  end
end
