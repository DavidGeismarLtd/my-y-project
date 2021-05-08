class AddLocaleToGlobalConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :locale, :string, default: 'fr'
  end
end
