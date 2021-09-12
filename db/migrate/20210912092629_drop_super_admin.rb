class DropSuperAdmin < ActiveRecord::Migration[6.0]
  def change
    drop_table :super_admins

    main_account = Account.create!(
       subdomain: "app",
       domain: "yunoo.io",
       email: "david@superadmin.com",
       name: 'main_app'
    )

    super_admin = AccountOwner.create!(
      {
        email: 'david@superadmin.com',
        password: 'password',
        password_confirmation: 'password',
        account_id: main_account.id,
      }
    )
    super_admin.skip_confirmation!

    super_admin.save!

    main_account.account_owner = super_admin

    main_account.save
  end
end
