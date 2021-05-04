# frozen_string_literal: true
if !Rails.env.production?

  Account.destroy_all
  SuperAdmin.destroy_all
  # User.destroy_all
  # Administrator.destroy_all

  # Registration.destroy_all
  # Program.destroy_all
  # Category.destroy_all
  # Author.destroy_all
  # EditableField.destroy_all
  # Page.destroy_all

  # platform_account = Account.create!(
  #   name: "platform_yunoo",
  #   email: 'accountowner@platform.com',
  #   domain: nil,
  #   subdomain: nil,
  # )

  premium_account = Account.create!(
    name: 'premium-test',
    email: 'accountowner@premium.com',
    domain: 'lvh.me',
    subdomain: 'premium-test'
  )

  essential_account = Account.create!(
    name: 'essential-test',
    email: 'accountowner@essential.com',
    domain: 'lvh.me',
    subdomain: 'essential-test'
  )

  basic_account = Account.create!(
    name: 'basic-test',
    email: 'accountowner@basic.com',
    domain: 'lvh.me',
    subdomain: 'basic-test'
  )

  AppStyle.create(
    account: premium_account
  )
  AppStyle.create(
    account: essential_account
  )
  AppStyle.create(
    account: basic_account
  )

  GlobalConfig.create(
    account: premium_account,
    learning_api_key: ENV['LEARNING_API_KEY'],
    learning_company_id:  ENV['LEARNING_COMPANY_ID'],
    learning_sso_secret: ENV['SSO_SECRET']
  )
  GlobalConfig.create(
    account: essential_account
  )
  GlobalConfig.create(
    account: basic_account
  )
  basic_plan = Plan.create!(
    price_in_cents: 100,
    name: 'basic',
  )

  essential_plan = Plan.create!(
    price_in_cents: 200,
    name: 'essential',
  )

  premium_plan = Plan.create!(
    price_in_cents: 200,
    name: 'premium',
  )

  plan_subscription_basic =  PlansSubscription.create!(
    account_id: basic_account.id,
    plan_id: basic_plan.id
  )

  plan_subscription_essential =  PlansSubscription.create!(
    account_id: essential_account.id,
    plan_id: essential_plan.id
  )


    plan_subscription_premium =  PlansSubscription.create!(
      account_id: premium_account.id,
      plan_id: premium_plan.id
    )

    app_option_website = AppOption.create!(
      name: 'website',
      price_in_cents: 79,
    )

    premium_with_site_subscription = AppOptionsSubscription.create!(
      account_id: premium_account.id,
      app_option_id: app_option_website.id
    )

# Administrator.create!([
#               {
#                 email: 'david@superadmin.com',
#                 password: 'password',
#                 password_confirmation: 'password',
#                 super_admin: true,
#                 # account_id: platform_account.id
#               }
#             ])
  SuperAdmin.create!(
    {
      email: 'david@superadmin.com',
      password: 'password',
      password_confirmation: 'password',
    }
  )
  Administrator.create!([
                {
                  email: 'david@premiumplan.com',
                  password: 'password',
                  password_confirmation: 'password',
                  account_id: premium_account.id
                }
              ])
  Administrator.create!([
              {
                email: 'david@basicplan.com',
                password: 'password',
                password_confirmation: 'password',
                account_id: basic_account.id
              }
            ])

  User.create!(
      {
        email: 'user@premiumplan.com',
        password: 'password',
        password_confirmation: 'password',
        account_id: premium_account.id
      }
  )

  User.create!({
    email: 'user@basicplan.com',
    password: 'password',
    password_confirmation: 'password',
    account_id: basic_account.id
  })

  # (1..10).each do |number|
  #   User.create([
  #       {
  #         email: "dageismar+#{number}@gmail.com",
  #         password: 'password',
  #         password_confirmation: 'password',
  #       }
  #   ])
  # end
  # 3.times do
  #   Author.create(
  #     first_name: Faker::Name.first_name,
  #     last_name: Faker::Name.last_name,
  #     headline: Faker::Educator.degree,
  #     bio: Faker::Hipster.paragraph(
  #       sentence_count: 2,
  #       supplemental: true,
  #       random_sentences_to_add: 4
  #     )
  #   )
  # end

  # 20.times do
  #   program = Program.create(
  #     title: Faker::Book.title,
  #     headline: Faker::Marketing.buzzwords,
  #     description: Faker::Lorem.paragraph(
  #       sentence_count: 2,
  #       supplemental: false,
  #       random_sentences_to_add: 4
  #     ),
  #     duration_in_hours: (5..50).to_a.sample,
  #     goals: "<ul><li>#{Faker::Company.bs}</li><li>#{Faker::Company.bs}</li><li>#{Faker::Company.bs}</li></ul>",
  #     author_id: Author.ids.sample,
  #     category_id: Category.ids.sample,
  #     featured: [true, false].sample,
  #   )
  #   program.products.create(price_in_cents: (2000..5000).to_a.sample * 100)
  #   program.arguments.create(
  #     description: Faker::Company.bs,
  #     icon: Argument::ICONS.keys.sample
  #   )
  #
  #   # file = URI.open("https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg")
  #   # program.image_cover.attach(io: file, filename: 'default.jpg', content_type: 'image/jpg')
  # end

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
                               account_id: account.id,
                             })
      end
    end
  end
end
