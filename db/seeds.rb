# frozen_string_literal: true
Registration.destroy_all
Program.destroy_all
Category.destroy_all
Author.destroy_all
EditableField.destroy_all
Page.destroy_all

User.create([
              {
                email: 'david@zedental.com',
                password: 'password',
                password_confirmation: 'password',
                admin: true
              },
              {
                email: 'manu@zedental.com',
                password: 'password',
                password_confirmation: 'password',
                admin: true
              },
              {
                email: 'daviddjian@zedental.com',
                password: 'password',
                password_confirmation: 'password',
                admin: true
              },
              {
                email: 'axelassouline@zedental.com',
                password: 'password',
                password_confirmation: 'password',
                admin: true
              },
              {
                email: 'random@gmail.com',
                password: 'password',
                password_confirmation: 'password',
                admin: false
              },
              {
                email: 'jp.djian@zedental.com',
                password: 'password',
                password_confirmation: 'password',
                admin: true
              }
            ])
3.times do
  Author.create(
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    headline: Faker::Educator.degree,
    bio: Faker::Hipster.paragraph(
      sentence_count: 2,
      supplemental: true,
      random_sentences_to_add: 4
    )
  )
end

Category.create([
                  {
                    name: :dpc,
                    subtitle: Faker::Company.bs,
                    description: 'Le développement professionnel continu (DPC) a pour objectif le maintien et l’actualisation des connaissances et des compétences ainsi que l’amélioration des pratiques. Zedental est un organisme de formation agréé par l’Agence Nationale du DPC pour concevoir des formations à l’attention des Chirurgiens dentistes, salariés et libéraux de France. Notre numéro d’agrément est le 9976 : nos formations suivent les orientations nationales définies par le Ministère de la Santé.',
                    long_description: 'Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.'
                  },
                  {
                    name: :university_certification,
                    subtitle: Faker::Company.bs,
                    description: 'Ces programmes innovants délivrent un Certificat de Compétence Clinique ou une Attestation Universitaire de Formation.',
                    long_description: 'Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.'
                  },
                  {
                    name: :masterclass,
                    subtitle: Faker::Company.bs,
                    description: "Une classe de maître, ou cours de maître, est un cours de perfectionnement et de partage d'expérience donné par l'expert d'une discipline"
                  }
                ])

20.times do
  program = Program.create(
    title: Faker::Book.title,
    headline: Faker::Marketing.buzzwords,
    description: Faker::Lorem.paragraph(
      sentence_count: 2,
      supplemental: false,
      random_sentences_to_add: 4
    ),
    duration_in_hours: (5..50).to_a.sample,
    goals: "<ul><li>#{Faker::Company.bs}</li><li>#{Faker::Company.bs}</li><li>#{Faker::Company.bs}</li></ul>",
    author_id: Author.ids.sample,
    category_id: Category.ids.sample,
    featured: [true, false].sample,
    published: [true, false].sample
  )
  program.products.create(price_in_cents: (2000..5000).to_a.sample * 100)
  program.arguments.create(
    description: Faker::Company.bs,
    icon: Argument::ICONS.keys.sample
  )

  # file = URI.open("https://res.cloudinary.com/dockcyr0z/image/upload/v1598369435/vb13pcfoit64mylb2zzob0pzbt1n.jpg")
  # program.image_cover.attach(io: file, filename: 'default.jpg', content_type: 'image/jpg')
end

editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
editables = YAML.safe_load(File.open(editable_config_path.to_s))

editables['pages'].each do |page_name, page_config|
  page = Page.create(
    name: page_name,
    description: page_config['description'],
    kind: page_config['kind']
  )
  page_config['fields'].each do |field_name, field_config|
    EditableField.create({
                           label: field_name,
                           kind: field_config['kind'],
                           value: field_config['value'],
                           page_id: page.id
                         })
  end
end
