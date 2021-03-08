FactoryBot.define do
  factory :author do
    first_name { 'Paul' }
    last_name { 'Matout' }
    headline { 'Super dentiste' }
    bio { 'Il a une dent contre les caries' }
    email { 'pedagogie@ecommerce-premium.com' }
  end
end
