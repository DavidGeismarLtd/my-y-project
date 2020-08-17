Training.delete_all
Trainer.delete_all
Category.delete_all
EditableField.delete_all
Page.delete_all

3.times do
  Trainer.create(
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    headline: Faker::Educator.degree,
    bio: Faker::Hipster.paragraph(sentence_count: 2, supplemental: true, random_sentences_to_add: 4)
  )
end


Category.create([
  {
    name: "dpc",
    subtitle: Faker::Company.bs,
    description: "Le développement professionnel continu (DPC) a pour objectif le maintien et l’actualisation des connaissances et des compétences ainsi que l’amélioration des pratiques. Zedental est un organisme de formation agréé par l’Agence Nationale du DPC pour concevoir des formations à l’attention des Chirurgiens dentistes, salariés et libéraux de France. Notre numéro d’agrément est le 9976 : nos formations suivent les orientations nationales définies par le Ministère de la Santé."
  },
  {
    name: "attestation universitaire",
    subtitle: Faker::Company.bs,
    description: "Ces programmes innovants délivrent un Certificat de Compétence Clinique ou une Attestation Universitaire de Formation."
  },
  {
    name: "masterclass",
    subtitle: Faker::Company.bs,
    description: "Une classe de maître, ou cours de maître, est un cours de perfectionnement et de partage d'expérience donné par l'expert d'une discipline"
  },
])

5.times do
  Training.create(
    title: Faker::Book.title,
    headline: Faker::Marketing.buzzwords,
    description: Faker::Lorem.paragraph(sentence_count: 2, supplemental: false, random_sentences_to_add: 4),
    price_in_cents: (2000..5000).to_a.sample * 100,
    duration_in_hours: (5..50).to_a.sample,
    trainer_id: Trainer.ids.sample,
    category_id: Category.ids.sample,
    featured: [true, false].sample
  )
end


page = Page.create(
  name: 'home',
  description: 'the root page of zedental',
  kind: 'static'
)

page.editable_fields = EditableField.create([
  {
    label: :hero_title,
    kind: :text,
    value: 'Un catalogue incisif de formations décisives pour votre carrière.'
  },
  {
    label: :hero_subtitle,
    kind: :text,
    value: 'Masterclass, DPC, attestations universitaires, le meilleur pour votre parcours professionnel.'
  },
  {
    label: :hero_background_image,
    kind: :background_image,
    value: '/assets/home-hero.jpg'
  },
  {
    label: :scientific_comity_image,
    kind: :image
  }
])
