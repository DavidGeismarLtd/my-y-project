FactoryBot.define do
  factory :category do
    name { ['dpc', 'attestation universitaire', 'masterclass'] }
    description { Faker::Company.bs }
  end
end
