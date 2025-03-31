class AddNotNullConstraintsToAccounts < ActiveRecord::Migration[7.0]
  def up
    # Update any existing null values with appropriate defaults
    Account.where(payment_processor: nil).update_all(payment_processor: 'stripe')  # or 'paystack', based on your logic
    # Account.where(payment_mode: nil).update_all(payment_mode: 'production')               # adjust as needed
    Account.where(catalog_mode: nil).update_all(catalog_mode: 'single')             # adjust as needed
    Account.where(default_catalog_entity: nil).update_all(default_catalog_entity: 'product')  # adjust as needed
    Account.where(demo_status: nil).update_all(demo_status: false)
    Account.where(entity_enabled: nil).update_all(entity_enabled: false)

    change_column_null :accounts, :payment_processor, false
    # change_column_null :accounts, :payment_mode, false
    change_column_null :accounts, :catalog_mode, false
    change_column_null :accounts, :default_catalog_entity, false
    change_column_null :accounts, :demo_status, false
    change_column_null :accounts, :entity_enabled, false
  end

  def down
    change_column_null :accounts, :payment_processor, true
    # change_column_null :accounts, :payment_mode, true
    change_column_null :accounts, :catalog_mode, true
    change_column_null :accounts, :default_catalog_entity, true
    change_column_null :accounts, :demo_status, true
    change_column_null :accounts, :entity_enabled, true
  end
end
