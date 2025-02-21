class AddDefaultHrefStyles < ActiveRecord::Migration[6.0]
  def change
    change_column_default :app_styles, :font_href, "https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap"
    change_column_default :app_styles, :font_css_rule, "'Raleway', sans-serif;"
  end
end
