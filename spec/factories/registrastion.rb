FactoryBot.define do
  factory :registration do
    association :program
    association :user
  end
end
