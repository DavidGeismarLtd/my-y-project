# frozen_string_literal: true

unless Rails.env.production?
  include Rails.application.routes.url_helpers

  Account.destroy_all
  Plan.destroy_all
  AppOption.destroy_all
  SuperAdmin.destroy_all

  price = 100
  accounts = Rails.env.preview? ? %w[premium] : %w[premium basic]

  accounts.each do |plan_type|
    plan = Plan.create!(
      price: price,
      name: plan_type
    )

    price += 100

    domain = Rails.env.preview? ? 'herokuapp.com' : 'lvh.me'
    subdomain = Rails.env.preview? ? ENV['HEROKU_APP_NAME'] : "#{plan_type}-test"

    account = Account.create!(
      name: "#{plan_type}-test",
      email: "accountowner@#{plan_type}.com",
      domain: domain,
      subdomain: subdomain
    )

    admin = Administrator.new(email: account.email, account_id: account.id)
    admin.save(validate: false)
    account.account_owner = admin
    account.save
    # stripe_account = Stripe::Account.create({
    #                                           type: 'standard',
    #                                           country: 'FR',
    #                                           email: account.email
    #                                         })

    # # account_link = Stripe::AccountLink.create({
    # #                                             account: stripe_account.id,
    # #                                             refresh_url: 'http://app.yunoo.io',
    # #                                             return_url: ENV['MARKETING_SITE'],
    # #                                             type: 'account_onboarding'
    # #                                           })
    GlobalConfig.create!(
      stripe_account: {
        "id": ENV['STRIPE_STAGING_CONNECTED_ACCOUNT_ID']
      },
      # stripe_account_link: account_link,
      account_id: account.id,
      learning_company_id: ENV['LEARNING_COMPANY_ID'],
      learning_api_key: ENV['LEARNING_API_KEY'],
      learning_sso_secret: ENV['SSO_SECRET'],
      lms_base_url: ENV['LMS_BASE_URL']
    )
    AppStyle.create!(
      account_id: account.id
    )
    account.create_page_and_fields

    Shop.create(
      account_id: account.id,
      locale: 'fr',
      currency: 'EUR',
      default: true,
    )
    PlansSubscription.create!(
      account_id: account.id,
      plan_id: plan.id
    )
  end

  Account.find_each.each do |account|
    Sync360Service.call(account.id)
  end

  4.times do
    Argument.create(
      description: Faker::Company.bs,
      icon: %w[clock chat check bookmark].sample
    )
  end

  Author.first.update(
    first_name: 'David',
    last_name: 'GEISMAR',
    headline: 'Formateur expert',
    bio: 'Plus de 10 ans d exp dans la formation'
  )

  # TODO create a selectable with no product

  Program.find_each.each do |program|
    program.update(
      session_subscription_mode: %w[sliding unique selectable].sample,
      publication_status: %w[published].sample,
      upcoming_date: [nil, nil, Date.parse('12/12/2023')].sample,
      headline: 'random',
      duration_in_hours: 15,
      argument_ids: Argument.all.pluck(:id)
    )

    Ticket.create(
      first_name: Faker::Name.first_name,
      last_name: Faker::Name.last_name,
      email: Faker::Internet.email,
      message: Faker::Company.bs,
      program_id: program.id
    )

    GroupItem.create(
      group: Group.order('RANDOM()').first,
      item_type: 'Program',
      item_id: program.id
    )

    Product.create(
      item: program,
      price: [100, 250.5, 300].sample
    )
  end

  Session.limit(3).each do |session|
    Product.create(
      item: session,
      price: [100, 250.5, 300].sample
    )
    GroupItem.create(
      group: Group.order('RANDOM()').first,
      item_type: 'Session',
      item_id: session.id
    )
  end

  # app_option_website = AppOption.create!(
  #   name: 'website',
  #   price: 79,
  # )

  # premium_with_site_subscription = AppOptionsSubscription.create!(
  #   account_id: Account.find_by_name('premium-test').id,
  #   # app_option_id: app_option_website.id
  # )

  SuperAdmin.create!(
    {
      email: 'david@superadmin.com',
      password: 'password',
      password_confirmation: 'password'
    }
  )

  Administrator.create!([
                          {
                            email: 'david@premiumplan.com',
                            password: 'password',
                            password_confirmation: 'password',
                            account_id: Account.find_by_name('premium-test').id
                          }
                        ])

  User.create!(
    {
      email: 'user@premiumplan.com',
      password: 'password',
      password_confirmation: 'password',
      account_id: Account.find_by_name('premium-test').id
    }
  )

  Session.find_each do |session|
    Registration.create(
      user_id: User.first.id,
      session_id: session.id
    )
  end
  # Administrator.create!([
  #             {
  #               email: 'david@basicplan.com',
  #               password: 'password',
  #               password_confirmation: 'password',
  #               account_id: Account.find_by_name('basic-test').id
  #             }
  #           ])

  # User.create!({
  #   email: 'user@basicplan.com',
  #   password: 'password',
  #   password_confirmation: 'password',
  #   account_id: Account.find_by_name('basic-test').id
  # })

  editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
  editables = YAML.safe_load(File.open(editable_config_path.to_s))
  Account.find_each do |account|
    editables['pages'].each do |page_name, page_config|
      page = Page.create(
        name: page_name,
        description: page_config['description'],
        kind: page_config['kind'],
        account_id: account.id
      )
      page_config['fields'].each do |field_name, field_config|
        EditableField.create({
                               label: field_name,
                               kind: field_config['kind'],
                               value: field_config['value'],
                               page_id: page.id,
                               account_id: account.id
                             })
      end
    end
  end
end
