class FixNotNullConstraintsForAccount < ActiveRecord::Migration[7.0]
  def up
    # Update existing records with NULL values to false
    Account.where(auto_sync: nil).update_all(auto_sync: false)
    Account.where(demo_status: nil).update_all(demo_status: false)
    Account.where(self_register: nil).update_all(self_register: false)
    Account.where(stripe_active: nil).update_all(stripe_active: false)
    Account.where(subscription_active: nil).update_all(subscription_active: false)
    Account.where(blocked: nil).update_all(blocked: false)
    Account.where(sync_moodle_tenant: nil).update_all(sync_moodle_tenant: false)

    # Add NOT NULL constraints and ensure a default value is set for each column
    change_column_null :accounts, :auto_sync, false, false
    change_column_default :accounts, :auto_sync, false

    change_column_null :accounts, :demo_status, false, false
    change_column_default :accounts, :demo_status, false

    change_column_null :accounts, :self_register, false, false
    change_column_default :accounts, :self_register, false

    change_column_null :accounts, :stripe_active, false, false
    change_column_default :accounts, :stripe_active, false

    change_column_null :accounts, :subscription_active, false, false
    change_column_default :accounts, :subscription_active, false

    change_column_null :accounts, :blocked, false, false
    change_column_default :accounts, :blocked, false

    change_column_null :accounts, :sync_moodle_tenant, false, false
    change_column_default :accounts, :sync_moodle_tenant, false
  end

  def down
    # Revert NOT NULL constraints and default values if needed
    # This is an example for one, replicate for others as necessary
    change_column_null :accounts, :auto_sync, true
    change_column_default :accounts, :auto_sync, nil
  end
end
