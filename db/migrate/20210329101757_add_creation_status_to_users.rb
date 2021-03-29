class AddCreationStatusToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :learning_360_creation_status, :string
  end
end
