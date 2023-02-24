namespace :accounts do
  desc 'create main account'

  task :add_languages, %i[languages account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    language_codes = args[:languages].split ' '
    languages = Language.where(code: language_codes)
    gc = account.global_config
    languages.each do |language|
      GlobalConfigsLanguage.create(
        language: language,
        global_config: gc
      )
    end
  end

  desc 'checks if session is finished and cannot be accessed for programs selectable mode unique' do
    task check_session_finished: :environment do
      UnpublishProductswithPassedSessionsService.call
    end
  end

  desc 'add language if empty available languages'
  task add_default_language: :environment do
    Account.find_each do |account|
      if account.available_languages.empty?
        language = Language.find_by(code: account.default_locale)
        gc = account.global_config
        GlobalConfigsLanguage.create(
          language: language,
          global_config: gc
        )
      end
    end
  end

  desc 'add auto_sync to prod accounts'
  task auto_sync_accounts: :environment do
    %w[Demo Ecocert koida prestashop thetribe].each do |account_name|
      Account.find_by_name(account_name).update(auto_sync: true)
    end
  end

  desc 'sync all accounts'
  task sync_accounts: :environment do
    Benchmark.measure do
      Account.auto_sync.each(&:synchronise_remote_resources_with_transaction!)
    end
  end

  task :sync_account_with_lms, %i[account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    account.synchronise_remote_resources_with_transaction!
  end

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
      default: true
    )
    main_account.save
    main_account.create_page_and_fields
  end

  # bundle exec rake accounts:create_demo_account
  task :create_demo_account, %i[subdomain account_owner_email default_locale lms_type enterprise_features mode] => [:environment] do |_task, args|
    DemoAccountCreationService.call(
      subdomain: args[:subdomain],
      account_owner_email: args[:account_owner_email],
      default_locale: args[:default_language],
      lms_type: args[:lms_type],
      enterprise_features: args[:enterprise_features] == 'true',
      mode: args[:mode] || 'test'
    )
  end

  task :create_demo_accounts, %i[subdomains account_owner_email] => [:environment] do |_task, args|
    subdomains = args[:subdomains].split ' '
    subdomains.each do |subdomain|
      DemoAccountCreationService.call(
        subdomain: subdomain,
        account_owner_email: "davidgeismar+#{subdomain}@yunoo.io",
      )
    end
  end

  task :create_account, %i[subdomain account_owner_email default_language currency lms_type enterprise_features] => [:environment] do |_task, args|
    AccountCreationService.call(
      subdomain: args[:subdomain],
      account_owner_email: args[:account_owner_email],
      default_language: args[:default_language],
      currency: args[:currency],
      lms_type: args[:lms_type],
      enterprise_features: args[:enterprise_features] == 'true'
    )
  end

  task migrate_lms_id: [:environment] do |_task, _args|
    [
      Course,
      Skill,
      Group,
      Program,
      Session
    ].each do |lms_resource_klass|
      lms_resource_klass.find_each do |lms_resource|
        lms_resource.lms_id = lms_resource._id
        lms_resource.save(validate: false)
      end
    end
  end
end
