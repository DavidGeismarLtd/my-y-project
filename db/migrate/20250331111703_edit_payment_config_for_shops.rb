class EditPaymentConfigForShops < ActiveRecord::Migration[7.0]
  def change
    change_column_default :shops, :payment_config, {"fixed_fee"=>0.0, "first_tier_percentage"=>0.0, "third_tier_percentage"=>0.0, "second_tier_percentage"=>0.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000}
  end
end
