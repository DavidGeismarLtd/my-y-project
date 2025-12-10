class AddDefaultLanguageToGlobalConfigs < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def change
    add_column :global_configs, :default_locale, :string, default: 'fr'
  end
end
