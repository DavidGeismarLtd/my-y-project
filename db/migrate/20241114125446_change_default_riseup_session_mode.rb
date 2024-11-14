class ChangeDefaultRiseupSessionMode < ActiveRecord::Migration[7.0]
  def change
    change_column_default :accounts, :rise_up_session_mode, from: "session_group", to: "session"
  end
end
