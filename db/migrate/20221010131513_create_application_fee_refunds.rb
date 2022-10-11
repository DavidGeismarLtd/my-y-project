class CreateApplicationFeeRefunds < ActiveRecord::Migration[6.1]
  def change
    create_table :application_fee_refunds do |t|
      t.jsonb :stripe_data, null: false, default: '{}'
      t.references :payment_transaction, foreign_key: true
    end
  end
end
