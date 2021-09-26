class AddGoogleAnalyticsPropertyMeasurementId < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :google_analytics_measurement_id, :string
  end
end
