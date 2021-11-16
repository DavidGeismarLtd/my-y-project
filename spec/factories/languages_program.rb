FactoryBot.define do
  factory :languages_program do
    association :language
    association :program
  end
end
