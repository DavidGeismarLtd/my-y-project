FactoryBot.define do
  factory :organization_form do
    name { 'org' }
    phone { '+33666027414' }
    email { 'dageismar@gmail.com' }
    first_name { 'David' }
    last_name { 'GEISMAR' }
    learners_count { 'one' }
  end
end
