class CreateGlobalConfigsLanguage < ActiveRecord::Migration[6.0]
  def change
    create_table :global_configs_languages do |t|
      t.references :global_config, null: false, foreign_key: true
      t.references :language, null: false, foreign_key: true
      t.timestamps
    end

    # GlobalConfig.find_each do |gc|
    #   lang = gc.account.shop.locale
    #   GlobalConfigsLanguage.create(
    #     language: Language.find_by_code(lang),
    #     global_config: gc
    #   )
    # end
  end
end
