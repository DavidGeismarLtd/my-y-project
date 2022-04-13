class RemoveNotNullConstraintSessionIdRegistrations < ActiveRecord::Migration[6.1]
  def change
    change_column_null :registrations, :session_id, true
  end
end
