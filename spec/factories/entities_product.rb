FactoryBot.define do
  factory :entities_product do
    entity { association :entity, account: }
    product { association :product, account: }
    account { entity.account } 

    # after(:build) do |entity|
    #   entity.logo.attach(io: File.open(Rails.root.join("spec/fixtures/files/sample_logo.png")), filename: "sample_logo.png", content_type: "image/png")
    #   entity.banner.attach(io: File.open(Rails.root.join("spec/fixtures/files/sample_banner.png")), filename: "sample_banner.png", content_type: "image/png")
    # end
  end
end