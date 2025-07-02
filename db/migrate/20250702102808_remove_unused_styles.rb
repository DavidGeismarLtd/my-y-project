class RemoveUnusedStyles < ActiveRecord::Migration[7.0]
  def change
    remove_column :app_styles, :btn_secondary_background_color
    remove_column :app_styles, :btn_secondary_text_color
    remove_column :app_styles, :btn_tertiary_background_color
    remove_column :app_styles, :btn_tertiary_text_color
    remove_column :app_styles, :callback_modal_background
    remove_column :app_styles, :tag_background_color
    remove_column :app_styles, :tag_text_color
    remove_column :app_styles, :base_text_color
  end
end