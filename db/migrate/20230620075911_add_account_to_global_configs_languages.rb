class AddAccountToGlobalConfigsLanguages < ActiveRecord::Migration[7.0]
  def change
    add_reference :global_configs_languages, :account, foreign_key: true
    change_column_null :global_configs_languages, :account_id, false
  end
end
