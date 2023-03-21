class AddGlobalConfigsRiseUpTokenDetails < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :rise_up_access_token_details, :jsonb
  end
end
