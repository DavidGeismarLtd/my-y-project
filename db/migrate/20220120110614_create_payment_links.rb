class CreatePaymentLinks < ActiveRecord::Migration[6.1]
  def change

    # payment links will first only be available for program in unique session mode
    create_table :payment_links do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :locale, default: 'fr'
      t.string :cancel_url
      t.string :success_url
      t.string :email
      t.timestamps
    end

    create_table :payment_links_products do |t|
      t.references :account, null: false, foreign_key: true
      t.references :payment_link, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.timestamps
    end
  end
end
