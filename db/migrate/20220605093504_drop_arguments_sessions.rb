class DropArgumentsSessions < ActiveRecord::Migration[6.1]
  def change
    drop_table :arguments_sessions
  end
end
