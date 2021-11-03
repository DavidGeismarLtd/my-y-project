namespace :accounts do
  desc 'create main account'
  task create_main_account: :environment do
    Account.create!(
      subdomain: 'app',
      domain: ENV['APP_DOMAIN'],
      email: 'david@superadmin.com',
      name: 'main_app'
    )

    main_account = Account.find_by_name('main_app')

    super_admin = AccountOwner.create!(
      {
        email: 'david@superadmin.com',
        password: 'password',
        password_confirmation: 'password',
        account_id: main_account.id
      }
    )

    main_account.account_owner = super_admin
    AppStyle.create!(
      account_id: main_account.id
    )
    Shop.create(
      account_id: main_account.id,
      locale: 'fr',
      currency: 'EUR',
      default: true,
    )
    main_account.save
    main_account.create_page_and_fields
  end

  task :create_demo_account, [:subdomain, :account_owner_email] => [:environment] do |task, args|
    Account.create!(
      subdomain: args[:subdomain],
      domain: ENV['APP_DOMAIN'],
      email: 'davidgeismar@yunoo.io',
      name: args[:subdomain]
    )

    demo_account = Account.find_by_name(args[:subdomain])

    super_admin = AccountOwner.create!(
      {
        email: args[:account_owner_email],
        password: 'password',
        password_confirmation: 'password',
        account_id: demo_account.id
      }
    )

    demo_account.account_owner = super_admin
    AppStyle.create!(
      account_id: demo_account.id
    )

    PlansSubscription.create(
      plan: Plan.find_by_name('premium'),
      account: demo_account
    )
    GlobalConfig.create!(
      account_id: demo_account.id,
      stripe_account: {
        "id": "acct_1ISJ3cIZF7JaAS7j"
      }
    )

    Shop.create!(
      account_id: demo_account.id,
      locale: 'fr',
      currency: 'EUR',
      default: true,
    )
    demo_account.save
    demo_account.create_page_and_fields
  end
end
