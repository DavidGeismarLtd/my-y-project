class DropAdministrators < ActiveRecord::Migration[6.0]
  def change
    class OldAdministrator < ActiveRecord::Base
       self.table_name = "administrators"
       devise :invitable, :database_authenticatable, :registerable,
              :recoverable, :validatable, :rememberable, :confirmable, request_keys: %i[subdomain domain]
       devise :omniauthable, omniauth_providers: %i[facebook google_oauth2]

     end

    results.to_a.each do |admin|
      # SKIP EMAIL
      u = Administrator.new(
        email: admin["email"],
        password: admin["password"],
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
