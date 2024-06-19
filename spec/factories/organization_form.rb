FactoryBot.define do
  factory :organization_form do
    name { 'org' }
    phone { '+33666027414' }
    email { 'dageismar@gmail.com' }
    password { 'password' }
    first_name { 'David' }
    last_name { 'GEISMAR' }
    learners_count { 'one' }
    form_type { 'create_organization_owner' }
    catalog_id { create(:catalog).id }
    catalog { create(:catalog) }
  end
end
