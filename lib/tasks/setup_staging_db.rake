namespace :staging_server do
  desc 'Reset staging db'

  task setup_accounts: :environment do
    Account.find_each do |account|
      gc = account.global_config
      gc.maintenance_mode = false
      gc.save!

      account.subdomain = account.name.gsub(' ', '').underscore
      account.domain = 'yunoo-staging.com'
      account.stripe_payment_mode = 'test'
      account.stripe_account_mode = 'test'
      account.save!
      unless User.find_by(email: 'davidgeismar@yunoo.io', account_id: account.id)
        manager = Manager.new(
          email: 'davidgeismar@yunoo.io',
          password: 'password',
          password_confirmation: 'password',
          account_id: account.id
        )
        manager.skip_confirmation!
        manager.save(validate: false)
      end
    end
  end
end
