class CreateAccountsLanguages < ActiveRecord::Migration[7.0]
  def change
    create_table :accounts_languages do |t|
      t.references :language, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.boolean :is_default

      t.timestamps
    end
    remove_column :global_configs_languages, :account_id
  end
end
