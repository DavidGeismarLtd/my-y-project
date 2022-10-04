class AddActiveFundingsFilterToAccount < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :active_fundings_filter, :boolean, default: false
  end
end
