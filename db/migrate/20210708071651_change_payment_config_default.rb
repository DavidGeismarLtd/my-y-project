class ChangePaymentConfigDefault < ActiveRecord::Migration[6.0]
  def change
     change_column_default(:shops, :payment_config, {"fixed_fee"=>0.0, "first_tier_percentage"=>7.5, "third_tier_percentage"=>3.5, "second_tier_percentage"=>5.0, "low_monthly_revenue_limit" => 1000 * 100, "high_monthly_revenue_limit" => 10_000 * 100})
  end
end
