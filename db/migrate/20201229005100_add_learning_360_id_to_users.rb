class AddLearning360IdToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :learning_360_id, :string
  end
end
