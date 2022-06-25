FactoryBot.define do
  factory :collaborator do
    association :account
    email = Faker::Internet.email
    email { email }
    lms_email { email }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    type { 'Collaborator' }
  end
end
