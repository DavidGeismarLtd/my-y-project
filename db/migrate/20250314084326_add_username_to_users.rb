class AddUsernameToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :username, :string
    # unique index on username + account_id
    add_index :users, %i[username account_id], unique: true
    # set username to email for existing users
    User.find_each do |user|
      user.update(username: user.email)
    end

    change_column_null :users, :username, false
  end
end
