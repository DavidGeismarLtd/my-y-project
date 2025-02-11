class AddRiseupCloudToAccouts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :riseup_cloud, :string, default: 'aws'
  end
end
