# frozen_string_literal: true

unless Rails.env.production?
  include Rails.application.routes.url_helpers
  Rails.cache.clear
  GlobalConfig.destroy_all
  Account.destroy_all
  User.destroy_all
  Plan.destroy_all
  AppOption.destroy_all
  Language.destroy_all


  data = {
    "fr":    "French",
    "en":    "English",
    "de":    "German",
    "es":    "Spanish",
    "it":    "Italian",
    "ru":    "Russian",
    "pt":    "Portuguese",
    "nl":    "Dutch",
    "ja":    "Japanese",
    "ko":    "Korean",
    "tr": "Turkish",
    "zh-CN": "Chinese",
  }

  data.each do |key, value|
    Language.create(
      code: key,
      name: value
    )
  end

  price = 100
  accounts = Rails.env.preview? ? %w[premium] : %w[basic premium]
  # create class_method for fr and en
  fr_language = Language.find_by_code('fr')

  en_language = Language.find_by_code('en')
  accounts.each do |account_name|
    plan = Plan.create!(
      price: price,
      name: account_name
    )

    price += 100

    domain = Rails.env.preview? ? 'herokuapp.com' : 'lvh.me'
    subdomain = Rails.env.preview? ? ENV['HEROKU_APP_NAME'] : "#{account_name}"

    account = Account.create!(
      name: "#{account_name}",
      email: "accountowner@#{account_name}.com",
      domain: domain,
      subdomain: subdomain,
      stripe_account_mode: "test",
    )
    ActsAsTenant.current_tenant = account
    account_owner = AccountOwner.new(
      email: account.email,
      account_id: account.id,
      password: 'password',
      password_confirmation: 'password'
    )
    account_owner.skip_confirmation!
    account_owner = AccountOwner.new(email: account.email, account_id: account.id)
    account_owner.skip_confirmation!
    account_owner.save(validate: false)
    account.account_owner = account_owner
    account.save
    ActsAsTenant.current_tenant = account
    gc = GlobalConfig.new(
      stripe_account: {
        "id": ENV['STRIPE_STAGING_CONNECTED_ACCOUNT_ID']
      },
      # stripe_account_link: account_link,
      account_id: account.id,
      learning_company_id: ENV['LEARNING_COMPANY_ID'],
      learning_api_key: ENV['LEARNING_API_KEY'],
      learning_sso_secret: ENV['SSO_SECRET'],
      lms_base_url: ENV['LMS_BASE_URL'],
      backoffice_language: 'en',
      default_locale: 'en'
    )
    gc.save!
    gc.global_configs_languages.create!(
      language_id: fr_language.id
    )
    gc.global_configs_languages.create!(
      language_id: en_language.id
    )
    AppStyle.create!(
      account_id: account.id
    )
    account.create_page_and_fields

    Shop.create(
      account_id: account.id,
      currency: 'EUR',
    )
    PlansSubscription.create!(
      account_id: account.id,
      plan_id: plan.id
    )
    account.create_billing_detail!(
      send_invoice_after_checkout: true,
      company_name: Faker::Company.bs,
      company_number: Faker::Company.ein,
      line_1_address: Faker::Address.street_address,
      city: Faker::Address.city,
      country: Faker::Address.country,
      postal_code: Faker::Address.postcode,
      email: Faker::Internet.email,
      tax_number: Faker::Finance.vat_number
    )
    Sync360Service.call(account.id)

    admin = Manager.new(
      email: "admin@#{account.name}.com",
      password: 'password',
      password_confirmation: 'password',
      account_id: account.id
    )
    admin.skip_confirmation!
    admin.save(validate: false)

    customer = Customer.new(
      email: "customer@#{account.name}.com",
      password: 'password',
      password_confirmation: 'password',
      account_id: account.id
    )
    customer.skip_confirmation!
    customer.save!
    account.authors.first.update(
      first_name: 'David',
      last_name: 'GEISMAR',
      headline: 'Formateur expert',
      bio: 'Plus de 10 ans d exp dans la formation'
    )

    account.sessions.each do |session|
      Registration.create(
        user_id: Customer.first.id,
        session_id: session.id
      )
    end
  end


  3.times do
    Argument.create(
      description: Faker::Company.bs,
      icon: %w[clock chat check bookmark].sample
    )
  end

  # TODO create a selectable with no product
  Account.find_each do |account|
    ActsAsTenant.current_tenant = account
    account.programs.each do |program|
      program.update!(
        session_subscription_mode: %w[unique selectable].sample,
        publication_status: 'published',
        upcoming_date: [nil, nil, Date.parse('12/12/2023')].sample,
        headline: 'random',
        duration_in_hours: 15,
        argument_ids: Argument.all.pluck(:id),
        recommended_program_ids: Program.first(3).pluck(:id),
        languages: [Language.first]
      )

      Ticket.create!(
        first_name: Faker::Name.first_name,
        last_name: Faker::Name.last_name,
        email: Faker::Internet.email,
        message: Faker::Company.bs,
        program_id: program.id
      )

      GroupItem.create!(
        group: Group.order('RANDOM()').first,
        item_type: 'Program',
        item_id: program.id
      )

      Product.create!(
        item: program,
        price: [100, 250.5, 300].sample
      )
    end

    account.sessions.limit(3).each do |session|
      Product.create!(
        item: session,
        price: [100, 250.5, 300].sample
      )
      GroupItem.create!(
        group: Group.order('RANDOM()').first,
        item_type: 'Session',
        item_id: session.id
      )
    end
  end

  main_account = Account.create!(
     subdomain: "app",
     domain: "lvh.me",
     email: "david@superadmin.com",
     name: 'main_app'
  )

  main_account.create_global_config(
    stripe_account: {
      "id": ENV['STRIPE_STAGING_CONNECTED_ACCOUNT_ID']
    },
    # stripe_account_link: account_link,
    account_id: main_account.id,
    learning_company_id: ENV['LEARNING_COMPANY_ID'],
    learning_api_key: ENV['LEARNING_API_KEY'],
    learning_sso_secret: ENV['SSO_SECRET'],
    lms_base_url: ENV['LMS_BASE_URL']
  )

  main_account.global_config.global_configs_languages.create!(
    language_id: fr_language.id
  )
  main_account.global_config.global_configs_languages.create!(
    language_id: en_language.id
  )
  ActsAsTenant.current_tenant = main_account

  super_admin = AccountOwner.new(
    email: 'david@superadmin.com',
    password: 'password',
    password_confirmation: 'password',
    account_id: main_account.id,
  )

  AppStyle.create!(
    account_id: main_account.id
  )

  Shop.create!(
    account_id: main_account.id,
    currency: 'EUR',
  )

  super_admin.skip_confirmation!

  super_admin.save!

  main_account.account_owner = super_admin

  main_account.save!

  main_account.create_page_and_fields

  # ActsAsTenant.without_tenant do
  #   ProgramsSkill.find_each do |ps|
  #     ps.visible = true
  #     ps.save!
  #   end
  # end
end
