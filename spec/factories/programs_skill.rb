FactoryBot.define do
  factory :programs_skill do
    association :account
    association :program
    association :skill
  end
end
