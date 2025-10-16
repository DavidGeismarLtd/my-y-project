class AddPreferredLanguageToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :preferred_language, :string
  end
end
