class RemoveEmailRecipientFromUsers < ActiveRecord::Migration[6.1]
  def change
    remove_column :users, :email_recipient
  end
end
