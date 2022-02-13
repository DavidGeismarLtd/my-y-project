class AddUniqueIndexUserSessionToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_index :registrations, [:session_id, :user_id], unique: true
  end
end
