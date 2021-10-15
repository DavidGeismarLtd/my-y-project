class AddNotNullConstraintsToColumns < ActiveRecord::Migration[6.0]
  def change
    change_column_null :arguments, :account_id, false
    change_column_null :authors, :account_id, false
    change_column_null :editable_fields, :account_id, false
    change_column_null :global_configs, :account_id, false
    change_column_null :programs, :account_id, false
    change_column_null :registrations, :account_id, false
    change_column_null :registrations, :session_id, false
    change_column_null :sessions, :program_id, false
    change_column_null :sessions, :account_id, false
    change_column_null :stripe_events, :account_id, false
  end
end
