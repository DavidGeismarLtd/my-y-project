FactoryBot.define do
  factory :organization_form do
    name { 'org' }
    phone { '+33666027414' }
    organization_owner_email { 'dageismar@gmail.com' }
    organization_owner_first_name { 'David' }
    organization_owner_last_name { 'GEISMAR' }
    learners_count { 'one' }
  end
end
