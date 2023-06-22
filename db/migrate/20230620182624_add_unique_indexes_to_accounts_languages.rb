class AddUniqueIndexesToAccountsLanguages < ActiveRecord::Migration[7.0]
  def change
    add_index :accounts_languages, [:account_id, :language_id], unique: true
    # add_index :accounts_languages, :account_id, unique: true, where: "(is_default is true)"
    # GlobalConfigsLanguage.find_each do |gcl|
    #   is_default = gcl.global_config.default_locale.downcase == gcl.language.code
    #   AccountsLanguage.create!(
    #     account_id: gcl.global_config.account_id, 
    #     language_id: gcl.language_id, 
    #     is_default: is_default
    #   )
    # end
  end
end
