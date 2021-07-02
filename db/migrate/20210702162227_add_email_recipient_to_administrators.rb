class AddEmailRecipientToAdministrators < ActiveRecord::Migration[6.0]
  def change
    add_column :administrators, :email_recipient, :boolean, default: false
  end
end
