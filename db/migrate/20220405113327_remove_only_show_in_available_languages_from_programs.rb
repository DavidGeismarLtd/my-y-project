class RemoveOnlyShowInAvailableLanguagesFromPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :only_show_in_available_languages
  end
end
