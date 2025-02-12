class AddDefaultHrefStyles < ActiveRecord::Migration[6.0]
  def change
    change_column_default :app_styles, :font_href, "https://fonts.googleapis.com/css2?family=Open+Sans:ital,wght@0,300..800;1,300..800&display=swap"
    change_column_default :app_styles, :font_css_rule, "'Open Sans', sans-serif;"
  end
end
