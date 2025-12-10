class AddTextColorCallbackModalToAppStyles < ActiveRecord::Migration[7.0]
  def change
    add_column :app_styles, :callback_modal_text_color, :string, default: "#FFFFFF"
  end
end
