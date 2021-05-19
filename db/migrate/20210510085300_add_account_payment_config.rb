class AddAccountPaymentConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :payment_config, :jsonb, null: false, default: {
      first_tier_percentage: 10,
      second_tier_percentage: 7.5,
      third_tier_percentage: 5,
      fixed_fee: 0.75*100
    }
  end
end
