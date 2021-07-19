class DropAdministrators < ActiveRecord::Migration[6.0]
  def change
    Administrator.find_each do |admin|
      # SKIP EMAIL
      u = User.new(
        type: 'Administrator',
        email: admin.email,
        password: admin.password,
        password_confirmation: admin.password_confirmation,
        email_recipient: admin.email_recipient,
        account_id: admin.account.id
      )
      u.skip_confirmation!
      u.save(validate: false)
    end
    drop_table :administrators
  end
end
