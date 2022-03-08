FactoryBot.define do
  factory :account_owner do
    email { 'account@owner.com' }
    password { 'password' }
    password_confirmation { 'password' }
  end
end
