FactoryBot.define do
  factory :language do
    code { Faker::Name.unique.name }
    name { Faker::Name.unique.name }
    trait :fr do
      code { 'fr' }
      name { 'french' }
    end

    trait :en do
      code { 'en' }
      name { 'english' }
    end
  end
end
