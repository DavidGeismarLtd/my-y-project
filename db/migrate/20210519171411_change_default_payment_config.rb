class ChangeDefaultPaymentConfig < ActiveRecord::Migration[6.0]
  def change
    change_column_default(:accounts, :payment_config, {"fixed_fee"=>0.0, "first_tier_percentage"=>7.5, "third_tier_percentage"=>3.5, "second_tier_percentage"=>5.0})
  end
end
