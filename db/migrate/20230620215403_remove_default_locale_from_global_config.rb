class RemoveDefaultLocaleFromGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    remove_column :global_configs, :default_locale, :string
    drop_table :global_configs_languages
  end
end
