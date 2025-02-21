class ChangeDefaultAppStyles < ActiveRecord::Migration[7.0]
  def change
    change_column_default :app_styles, :font_css_rule, "'Open Sans', sans-serif;"
    change_column_default :app_styles, :background_gradient_end, '#C25549'
    change_column_default :app_styles, :background_gradient_start, '#C25549'
    change_column_default :app_styles, :text_color_on_gradient, '#FFFFFF'
    change_column_default :app_styles, :btn_primary_background_color, '#F26A5B'
  end
end
