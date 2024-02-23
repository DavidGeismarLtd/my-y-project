class FixDatabaseConsistency < ActiveRecord::Migration[7.0]
  def change
      # Add foreign keys
      # add_foreign_key :training_budget_transactions, :organizations
      add_foreign_key :registrations, :products
      # add_foreign_key :registrations, :organizations
      add_foreign_key :registrations, :payment_transactions
      # add_foreign_key :registrations, :organization_credits
      # add_foreign_key :registrations, :training_budget_transactions
      # Assuming `registrations` table has `subscription_id` for Subscription associations
      # add_foreign_key :subscriptions, :registrations, column: :registration_id, on_delete: :nullify
  
      # Add unique indexes
      # Ensure no duplicate entries exist before adding these indexes or the migration will fail
      # add_index :training_budget_transactions, :registration_id, unique: true, if_not_exists: true
      # add_index :subscriptions, :forced_revocation_link_id, unique: true, if_not_exists: true
      # add_index :registrations, :self_ref_id, unique: true, if_not_exists: true
      # add_index :refunds, :self_ref_id, unique: true, if_not_exists: true
  end
end
