class DropPaymentLinks < ActiveRecord::Migration[7.0]
  def change
    # drop_table :payment_links_products
    # PaymentLink.destroy_all

    create_table :learning_items_payment_links do |t|
      # learning_item polymorphic
      t.references :learning_item, polymorphic: true, null: false
      t.references :payment_link, null: false, foreign_key: true
      t.timestamps
    end
    
    add_reference :payment_links, :organization, null: true, foreign_key: true
    add_reference :payment_links, :user, null: false, foreign_key: true
    add_reference :payment_links, :registration_request, null: true, foreign_key: true
    add_column :payment_links, :status, :string, null: false, default: 'pending'
    add_column :payment_links, :post_payment_action, :string, null: true
  end
end
