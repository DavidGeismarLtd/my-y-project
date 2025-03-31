class EditPaymentConfigForShops < ActiveRecord::Migration[7.0]
  def change
    # edit default value for payment_config for shops from
    # {"fixed_fee"=>0.0, "first_tier_percentage"=>7.5, "third_tier_percentage"=>3.5, "second_tier_percentage"=>5.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000},
    # to {"fixed_fee"=>0.0, "first_tier_percentage"=>0.0, "third_tier_percentage"=>0.0, "second_tier_percentage"=>0.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000}

    change_column_default :shops, :payment_config, {"fixed_fee"=>0.0, "first_tier_percentage"=>0.0, "third_tier_percentage"=>0.0, "second_tier_percentage"=>0.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000}
  end
end
