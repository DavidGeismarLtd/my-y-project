class AddTextColorOnGradient < ActiveRecord::Migration[6.0]
  def change
    add_column :app_styles, :text_color_on_gradient, :string
  end
end
