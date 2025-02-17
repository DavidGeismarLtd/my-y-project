class AddDefaultToStyles < ActiveRecord::Migration[6.0]
  def change
    change_column_default :app_styles, :btn_primary_background_color, '#4437C8'
    change_column_default :app_styles, :btn_primary_text_color, '#FFFAFC'
    change_column_default :app_styles, :btn_secondary_background_color, '#140027'
    change_column_default :app_styles, :btn_secondary_text_color, '#FFFAFC'
    change_column_default :app_styles, :callback_modal_background,'#0575e6'
    change_column_default :app_styles, :base_text_color, '#32325D'
    change_column_default :app_styles, :text_color_on_gradient, '#FFFAFC'
    change_column_default :app_styles, :background_gradient_start, '#0575E6'
    change_column_default :app_styles, :background_gradient_end, '#021B79'
  end
end
