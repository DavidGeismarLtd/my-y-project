class AddRiseUpSessionModeToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :rise_up_session_mode, :string, default: "session_group", null: false
  end
end
