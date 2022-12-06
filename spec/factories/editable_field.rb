FactoryBot.define do
  factory :editable_field do
    association :page, factory: :page
    association :account
    label { FFaker::Company.bs }
    kind { %w[image text].sample }
    value { FFaker::Company.bs }

    trait :with_image do
      kind { 'image' }
    end

    trait :with_text do
      kind { 'text' }
    end
  end
end
