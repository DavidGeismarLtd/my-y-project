# frozen_string_literal: true

unless Rails.env.production?
  include Rails.application.routes.url_helpers

  Account.destroy_all
  User.destroy_all
  Plan.destroy_all
  AppOption.destroy_all


  price = 100
  accounts = Rails.env.preview? ? %w[premium] : %w[basic premium]

  accounts.each do |account_name|
    plan = Plan.create!(
      price: price,
      name: account_name
    )

    price += 100

    domain = Rails.env.preview? ? 'herokuapp.com' : 'lvh.me'
    subdomain = Rails.env.preview? ? ENV['HEROKU_APP_NAME'] : "#{account_name}-test"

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
      locale: ['fr', 'en'].sample,
      currency: 'EUR',
      default: true,
    )
    PlansSubscription.create!(
      account_id: account.id,
      plan_id: plan.id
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


  4.times do
    Argument.create(
      description: Faker::Company.bs,
      icon: %w[clock chat check bookmark].sample
    )
  end

  # TODO create a selectable with no product
  Account.find_each do |account|
    ActsAsTenant.current_tenant = account
    account.programs.each do |program|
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

    account.sessions.limit(3).each do |session|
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
  end
  main_account = Account.create!(
     subdomain: "app",
     domain: "lvh.me",
     email: "david@superadmin.com",
     name: 'main_app'
  )

  super_admin = AccountOwner.new(
    email: 'david@superadmin.com',
    password: 'password',
    password_confirmation: 'password',
    account_id: main_account.id,
  )

  super_admin.skip_confirmation!

  super_admin.save!

  main_account.account_owner = super_admin

  main_account.save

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
