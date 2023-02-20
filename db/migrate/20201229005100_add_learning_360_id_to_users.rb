class AddLearning360IdToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :lms_id, :string
  end
end
