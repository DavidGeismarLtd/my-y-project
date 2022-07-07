FactoryBot.define do
  factory :author do
    association :account
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name   }
    headline { Faker::Lorem.sentences(number: 1) }
    avatar { fixture_file_upload(Rails.root.join('spec', 'support', 'assets', 'test-image.png'), 'image/png') }
    bio { Faker::Lorem.sentences(number: 1) }
    email { Faker::Internet.email }
  end
end
