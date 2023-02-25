class CreateShopsAndTransactions < ActiveRecord::Migration[6.0]
  def change
    create_table :shops do |t|
      t.references :account, null: false, foreign_key: true
      t.string :currency
      t.integer :current_month_revenue, default: 0
      t.integer :total_revenue, default: 0
      t.jsonb :payment_config, null: false, default: {
        first_tier_percentage: 10,
        second_tier_percentage: 7.5,
        third_tier_percentage: 5,
        fixed_fee: 0.75*100
      }
      t.string :locale
      t.boolean :default, default: false
      t.timestamps
    end

    # Account.find_each do |account|
    #   Shop.create(
    #     account: account,
    #     currency: account.global_config&.shop_currency || 'EUR',
    #     current_month_revenue: account.current_month_revenue,
    #     total_revenue: account.total_revenue,
    #     payment_config: account.payment_config,
    #     locale: account.global_config&.locale || 'fr',
    #   )
    # end

    create_table :payment_transactions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :shop, null: false, foreign_key: true
      t.jsonb :stripe_payment_intent, null: false, default: '{}'
      t.jsonb :stripe_checkout_session, null: false, default: '{}'
      t.integer :application_fee_amount
      t.integer :amount
      t.timestamps
    end
  end
end
