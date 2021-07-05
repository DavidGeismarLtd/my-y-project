FactoryBot.define do
  factory :editable_field do
    association :page, factory: :page
    association :account
    label { Faker::Company.bs }
    kind { %w[image text].sample }
    value { Faker::Company.bs }

    trait :with_image do
      kind { 'image' }
    end

    trait :with_text do
      kind { 'text' }
    end
  end
end
