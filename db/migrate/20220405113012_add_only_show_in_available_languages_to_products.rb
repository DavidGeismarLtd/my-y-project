class AddOnlyShowInAvailableLanguagesToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :only_show_in_available_languages, :boolean, default: false
  end
end
