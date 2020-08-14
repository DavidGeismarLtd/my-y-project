FactoryBot.define do
  factory :category do
    name { ['dpc', 'attestation universitaire', 'masterclass'].sample }
    subtitle { Faker::Company.bs }
    description { Faker::Company.bs }
  end
end
