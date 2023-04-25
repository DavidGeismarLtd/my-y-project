class AddDefaultLanguageToGlobalConfigs < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    add_column :global_configs, :default_locale, :string, default: 'fr'
    # Account.find_each do |account|
    #   sanitized = sanitize_sql_array(['update global_configs SET default_locale = ? where id = ?', account.shop.locale, account.global_config.id])
    #   ActiveRecord::Base.connection.execute(sanitized)
    # end
  end
end
