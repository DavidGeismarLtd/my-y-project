class Add360ApiKeysToGlobalConfigs < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :learning_company_id, :string
    add_column :global_configs, :learning_api_key, :string
  end
end
