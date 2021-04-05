FactoryBot.define do
  factory :author do
    association :account
    first_name { 'Paul' }
    last_name { 'Matout' }
    headline { 'Super dentiste' }
    bio { 'Il a une dent contre les caries' }
    email { 'pedagogie@yunoo.com' }
  end
end
