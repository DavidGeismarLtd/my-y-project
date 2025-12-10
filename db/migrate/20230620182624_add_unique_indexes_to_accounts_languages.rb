class AddUniqueIndexesToAccountsLanguages < ActiveRecord::Migration[7.0]
  def change
    add_index :accounts_languages, [:account_id, :language_id], unique: true
  end
end
