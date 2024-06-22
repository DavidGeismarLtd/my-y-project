namespace :staging_server do
  desc 'Reset staging db'

  task setup_accounts: :environment do
    # live staging account
    staging_stripe_account = {
      'id' => 'acct_1Lc8s1AR2BXLFdw0'
    }

    Account.find_each do |account|
      gc = account.global_config
      gc.maintenance_mode = false
      gc.stripe_account = staging_stripe_account
      gc.live_stripe_account_api_key = ENV['DEMO_LIVE_STRIPE_ACCOUNT_API_KEY']
      gc.test_stripe_account_api_key = ENV['DEMO_TEST_STRIPE_ACCOUNT_API_KEY']
      gc.save!
      account.individual_stripe_customer_portal_configuration_id = ENV['DEMO_CL_LIVE_STAGING_INDIVIDUAL_CUSTOMER_PORTAL_CONFIGURATION_ID']
      account.subdomain = account.name.gsub(' ', '').underscore
      account.domain = 'yunoo-staging.com'
      account.stripe_payment_mode = 'test'
      account.stripe_account_mode = 'live'
      account.save!
      unless User.find_by(email: 'davidgeismar@yunoo.io', account_id: account.id)
        manager = Manager.new(
          email: 'davidgeismar@yunoo.io',
          password: 'password',
          password_confirmation: 'password',
          account_id: account.id
        )
        manager.save(validate: false)
      end
    end
  end

  task reset_stripe_products: :environment do
    demos = Account.where("lower(subdomain) LIKE ?", "%demo%")
    demos.each do |demo|
      demo.published_products.each do |product|
        product.stripe_test_product_id = nil
        product.stripe_live_product_id = nil
        product.stripe_live_price_id = nil
        product.stripe_test_price_id = nil
        product.save(validate: false)
      end
    end
  end
  
  task :associate_stripe_staging_account, %i[account_name] => [:environment] do |_task, args|
    # live staging account
    staging_stripe_account = {
      'id' => 'acct_1Lc8s1AR2BXLFdw0'
    }
    account = Account.find_by_name(args[:account_name])
    gc = account.global_config
    gc.maintenance_mode = false
    gc.stripe_account = staging_stripe_account
    gc.save!
    account.stripe_payment_mode = 'test'
    account.stripe_account_mode = 'live'
    account.save!
  end
end
