class AddBackofficeLanguageToGlobalConfig < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :backoffice_language, :string, default: 'fr'
  end
end
