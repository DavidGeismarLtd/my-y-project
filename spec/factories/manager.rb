FactoryBot.define do
  factory :manager do
    password { 'password' }
    password_confirmation { 'password' }

    after(:create) do |manager|
      manager.skip_confirmation!
    end
  end
end
