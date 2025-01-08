class AddProductAccessPeriodInDaysToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :product_access_period_in_days, :integer
    remove_column :products, :user_deactivation_period_in_days, :integer
  end
end
