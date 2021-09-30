class CheckReferentialIntegriry < ActiveRecord::Migration[6.0]
  def change
    add_foreign_key :arguments, :accounts, column: :account_id, null: false
    add_foreign_key :authors, :accounts, column: :account_id, null: false
    add_foreign_key :editable_fields, :accounts, column: :account_id, null: false
    add_foreign_key :global_configs, :accounts, column: :account_id, null: false
    add_foreign_key :programs, :authors, column: :author_id, null: false
    add_foreign_key :programs, :accounts, column: :account_id, null: false
    add_foreign_key :registrations, :accounts, column: :account_id, null: false
    add_foreign_key :registrations, :sessions, column: :session_id, null: false
    add_foreign_key :sessions, :programs, column: :program_id, null: false
    add_foreign_key :sessions, :accounts, column: :account_id, null: false
    add_foreign_key :stripe_events, :accounts, column: :account_id, null: false
  end
end
