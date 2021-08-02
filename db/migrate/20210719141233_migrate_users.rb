class MigrateUsers < ActiveRecord::Migration[6.0]
  def change
    # add type customer to all users
    User.find_each do |user|
      user.type = 'Customer'
      user.save(validate: false)
    end
    # create admin and accountowner
    sql = 'Select * from administrators'
    administrators = ActiveRecord::Base.connection.execute(sql)
    administrators.to_a.each do |admin_attrs|
      account = Account.find_by(account_owner_id: admin_attrs['id'])
      if account
        admin_attrs.delete('id')
        u = AccountOwner.new(admin_attrs)
        # SKIP EMAIL
        u.skip_confirmation!
        u.save(validate: false)
        account.account_owner_id = u.id
        account.save(validate: false)
      else
        admin_attrs.delete('id')
        u = Administrator.new(admin_attrs)
        # SKIP EMAIL
        u.skip_confirmation!
        u.save(validate: false)
      end

    end
  end
end
