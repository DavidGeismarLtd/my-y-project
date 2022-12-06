FactoryBot.define do
  factory :language do
    code { FFaker::Name.unique.name }
    name { FFaker::Name.unique.name }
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
