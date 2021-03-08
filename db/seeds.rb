# frozen_string_literal: true
if !Rails.env.production?
  # Registration.destroy_all
  # Program.destroy_all
  # Category.destroy_all
  # Author.destroy_all
  # EditableField.destroy_all
  # Page.destroy_all
  User.destroy_all
  Administrator.destroy_all
  User.destroy_all

  Administrator.create([
                {
                  email: 'david@premiumplan.com',
                  password: 'password',
                  password_confirmation: 'password',
                }
              ])
Administrator.create([
              {
                email: 'edouard.tragin@360learning.com',
                password: 'password',
                password_confirmation: 'password',
              }
            ])

  User.create([
      {
        email: 'david@premiumplan.com',
        password: 'password',
        password_confirmation: 'password',
      }
  ])

  (1..10).each do |number|
    User.create([
        {
          email: "dageismar+#{number}@gmail.com",
          password: 'password',
          password_confirmation: 'password',
        }
    ])
  end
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

  # editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
  # editables = YAML.safe_load(File.open(editable_config_path.to_s))

  # editables['pages'].each do |page_name, page_config|
  #   page = Page.create(
  #     name: page_name,
  #     description: page_config['description'],
  #     kind: page_config['kind']
  #   )
  #   page_config['fields'].each do |field_name, field_config|
  #     EditableField.create({
  #                            label: field_name,
  #                            kind: field_config['kind'],
  #                            value: field_config['value'],
  #                            page_id: page.id
  #                          })
  #   end
  # end
end
