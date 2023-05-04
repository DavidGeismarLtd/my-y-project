class AddTextColorCallbackModalToAppStyles < ActiveRecord::Migration[7.0]
  def change
    add_column :app_styles, :callback_modal_text_color, :string, default: "#FFFFFF"
    AppStyle.find_each do |app_style|
      app_style.update(callback_modal_text_color: app_style.base_text_color)
    end
  end
end
