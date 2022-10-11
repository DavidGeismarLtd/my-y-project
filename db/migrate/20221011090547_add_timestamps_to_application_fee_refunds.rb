class AddTimestampsToApplicationFeeRefunds < ActiveRecord::Migration[6.1]
  def change
    add_timestamps :application_fee_refunds, null: true
  end
end
