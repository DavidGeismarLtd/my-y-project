class AddTotalApplicationFeeAmount < ActiveRecord::Migration[6.0]
  def change
    add_column :shops, :total_application_fee_amount, :integer, default: 0
  end
end
