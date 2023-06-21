class AddAccountToGlobalConfigsLanguages < ActiveRecord::Migration[7.0]
  def change
    add_reference :global_configs_languages, :account, foreign_key: true
    # GlobalConfigsLanguage.find_each do |gc_language|
    #   gc_language.account_id = gc_language.global_config.account_id
    #   gc_language.save!
    # end
    # add not null constraint to account_id
    change_column_null :global_configs_languages, :account_id, false
  end
end
