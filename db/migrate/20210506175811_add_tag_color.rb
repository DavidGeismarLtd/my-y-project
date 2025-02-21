class AddTagColor < ActiveRecord::Migration[6.0]
  def change
    add_column :app_styles, :tag_background_color, :string, default: '#FFD029'
    add_column :app_styles, :tag_text_color, :string, default: '#140027'
  end
end
