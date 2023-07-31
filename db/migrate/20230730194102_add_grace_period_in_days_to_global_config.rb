class AddGracePeriodInDaysToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :subscription_grace_period_in_days, :integer, default: 7
  end
end
