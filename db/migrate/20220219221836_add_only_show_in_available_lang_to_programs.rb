class AddOnlyShowInAvailableLangToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :only_show_in_available_languages, :boolean, default: false
  end
end
