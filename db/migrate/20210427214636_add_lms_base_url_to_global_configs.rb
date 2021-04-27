class AddLmsBaseUrlToGlobalConfigs < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :lms_base_url, :string
  end
end
