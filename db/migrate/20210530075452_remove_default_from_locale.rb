class RemoveDefaultFromLocale < ActiveRecord::Migration[6.0]
  def change
    change_column_default(:global_configs, :locale, nil)
  end
end
