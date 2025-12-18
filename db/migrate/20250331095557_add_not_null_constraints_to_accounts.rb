class AddNotNullConstraintsToAccounts < ActiveRecord::Migration[7.0]
  def up
    change_column_null :accounts, :payment_processor, false
    change_column_null :accounts, :catalog_mode, false
    change_column_null :accounts, :default_catalog_entity, false
    change_column_null :accounts, :demo_status, false
    change_column_null :accounts, :entity_enabled, false
  end

  def down
    change_column_null :accounts, :payment_processor, true
    change_column_null :accounts, :catalog_mode, true
    change_column_null :accounts, :default_catalog_entity, true
    change_column_null :accounts, :demo_status, true
    change_column_null :accounts, :entity_enabled, true
  end
end
