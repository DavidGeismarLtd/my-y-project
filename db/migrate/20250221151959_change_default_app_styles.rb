class ChangeDefaultAppStyles < ActiveRecord::Migration[7.0]
  def change
    change_column_default :app_styles, :font_href, from: "https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap", to: "https://fonts.googleapis.com/css2?family=Open+Sans:ital,wght@0,300..800;1,300..800&display=swap"
    change_column_default :app_styles, :font_css_rule, from: "'Raleway', sans-serif;", to: "'Open Sans', sans-serif;"
    change_column_default :app_styles, :background_gradient_end, from: '#EDFBF4', to: '#C25549'
    change_column_default :app_styles, :background_gradient_start, from: '#EDFBF4', to: '#C25549'
    change_column_default :app_styles, :text_color_on_gradient, from: '#2E3463', to: '#FFFFFF'
    change_column_default :app_styles, :btn_primary_background_color, from: '#F44B02', to: '#F26A5B'
    change_column_default :app_styles, :base_text_color, from: '#140027', to: '#32325D'
    change_column_default :app_styles, :tag_text_color, from: '#140027', to: '#32325D'
  end
end
