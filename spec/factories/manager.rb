FactoryBot.define do
  factory :manager do
    password { 'password' }
    password_confirmation { 'password' }
    onboarding_tour_completed { true }
  end
end
