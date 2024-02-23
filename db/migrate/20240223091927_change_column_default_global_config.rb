class ChangeColumnDefaultGlobalConfig < ActiveRecord::Migration[7.0]
  def change  
    change_column_default :global_configs, :enable_sign_ups, true
  end
end
