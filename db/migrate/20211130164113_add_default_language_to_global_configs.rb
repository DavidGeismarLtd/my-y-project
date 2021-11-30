class AddDefaultLanguageToGlobalConfigs < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :default_language, :string, default: 'fr'
    Account.find_each do |account|
      account.global_config.default_language = account.shop.locale
      account.save!
    end
  end
end
