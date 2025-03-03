FactoryBot.define do
  factory :entity do
    association :account
    name { FFaker::Company.unique.name }
    slug { name.parameterize }
    color { "#289399" }
    description {FFaker::Lorem.words(3).join(' ') }

    # after(:build) do |entity|
    #   entity.logo.attach(io: File.open(Rails.root.join("spec/fixtures/files/sample_logo.png")), filename: "sample_logo.png", content_type: "image/png")
    #   entity.banner.attach(io: File.open(Rails.root.join("spec/fixtures/files/sample_banner.png")), filename: "sample_banner.png", content_type: "image/png")
    # end
  end
end
