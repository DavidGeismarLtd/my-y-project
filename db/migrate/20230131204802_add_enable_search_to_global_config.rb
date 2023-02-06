class AddEnableSearchToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :enable_search, :boolean, default: false
  end
end
