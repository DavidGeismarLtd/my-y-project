class AddGaClient < ActiveRecord::Migration[6.0]
  def change
    rename_column(:accounts, :google_analytics_measurement_id, :yunoo_google_analytics_measurement_id)
    add_column(:global_configs, :google_analytics_measurement_id, :string)
    add_column(:global_configs, :google_analytics_account_id, :string)
  end
end
