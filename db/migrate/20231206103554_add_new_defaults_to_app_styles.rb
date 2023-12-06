class AddNewDefaultsToAppStyles < ActiveRecord::Migration[7.0]
  def change
    remove_column :app_styles, :callback_modal_text_color
    change_column_default :app_styles, :background_gradient_end, '#EDFBF4'
    change_column_default :app_styles, :background_gradient_start, '#EDFBF4'
    change_column_default :app_styles, :text_color_on_gradient, '#2E3463'
    # change_column_default :app_styles, :base_text_color, '#140027'
    change_column_default :app_styles, :btn_primary_background_color, '#F44B02'
    change_column_default :app_styles, :btn_primary_text_color, '#FFFAFC'
    change_column_default :app_styles, :btn_secondary_background_color, '#2E3463'
    change_column_default :app_styles, :btn_secondary_text_color, '#FFFAFC'
    change_column_default :app_styles, :btn_tertiary_background_color, '#E4F3EF'
    change_column_default :app_styles, :btn_tertiary_text_color, '#2E3463'
    # change_column_default :app_styles, :tag_background_color, '#FFD029'
    # change_column_default :app_styles, :tag_text_color, '#140027'
  end
end
