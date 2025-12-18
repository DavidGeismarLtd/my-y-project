class AddUsernameToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :username, :string
    # unique index on username + account_id
    add_index :users, %i[username account_id], unique: true
    change_column_null :users, :username, false
  end
end
