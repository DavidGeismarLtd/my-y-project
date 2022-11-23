class AddLmsNameToSessionsAndPathSessions < ActiveRecord::Migration[6.1]
  def change
    add_column :sessions, :lms_name, :string
  end
end
