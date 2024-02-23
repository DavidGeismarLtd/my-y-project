class FixDatabaseConsistencyIssues < ActiveRecord::Migration[7.0]
  def change
    # Adjust foreign key types to bigint
    # change_column :recommendable_products_recommended_products, :recommended_product_id, :bigint
    # change_column :recommendable_products_recommended_products, :recommendable_product_id, :bigint

    # # Add foreign keys
    # add_foreign_key :recommendable_products_recommended_products, :products, column: :recommended_product_id
    # add_foreign_key :recommendable_products_recommended_products, :products, column: :recommendable_product_id
    add_foreign_key :payment_transactions, :users, column: :user_id
    add_foreign_key :payment_transactions, :stripe_events, column: :stripe_event_id
    add_foreign_key :payment_transactions, :organizations, column: :organization_id

    # Configure cascading behavior
    # Assuming `subscription_id` column exists in `payment_transactions` table
    # You might need to remove the existing foreign key if it exists before adding a new one with the desired cascade behavior
    # remove_foreign_key :payment_transactions, :subscriptions if foreign_key_exists?(:payment_transactions, :subscriptions)
    # add_foreign_key :payment_transactions, :subscriptions, column: :subscription_id, on_delete: :nullify

    # Add missing indexes
    # Ensure these don't already exist to avoid duplication errors
    # add_index :quotes, :invoice_id, unique: true unless index_exists?(:quotes, :invoice_id)
    # add_index :payment_transactions, :subscription_id, unique: true unless index_exists?(:payment_transactions, :subscription_id)
  end
end
