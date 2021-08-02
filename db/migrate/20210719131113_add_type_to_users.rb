class AddTypeToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :type, :string
    add_column :users, :email_recipient, :boolean, default: false
  end
end
