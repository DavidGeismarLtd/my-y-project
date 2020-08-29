FactoryBot.define do
  factory :category do
    name { ['dpc', 'attestation universitaire', 'masterclass'].sample }
    subtitle { Faker::Company.bs }
    description { Faker::Company.bs }

    trait :dpc do
      name { 'dpc' }
    end

    trait :university do
      name { 'attestation universitaire' }
    end

    trait :masterclass do
      name { 'masterclass' }
    end
  end
end
