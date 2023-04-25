class MigrateUsers < ActiveRecord::Migration[6.0]
  def change
    # add type customer to all users
    # 70 users
    # 17 administrators
    # User.find_each do |user|
    #   user.type = 'Customer'
    #   user.save(validate: false)
    # end
    # # create admin and accountowner
    # sql = 'Select * from administrators'
    # administrators = ActiveRecord::Base.connection.execute(sql)
    # administrators.to_a.each do |admin_attrs|
    #   account = Account.find_by(account_owner_id: admin_attrs['id'])
    #   customer = Customer.find_by(email: admin_attrs['email'])
    #   if customer
    #     customer.destroy
    #   end
    #   admin_attrs.delete('id')
    #   if account
    #     u = AccountOwner.new(admin_attrs)
    #     # SKIP EMAIL
    #     u.skip_confirmation!
    #     u.save(validate: false)
    #     account.account_owner_id = u.id
    #     account.save(validate: false)
    #   else
    #     u = Administrator.new(admin_attrs)
    #     # SKIP EMAIL
    #     u.skip_confirmation!
    #     u.save(validate: false)
    #   end
    # end
  end
end
