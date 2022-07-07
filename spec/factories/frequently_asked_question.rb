FactoryBot.define do
  factory :frequently_asked_question do
    association :account
    content { Faker::Lorem.paragraphs(number: 1).first }
    yunoo_title { Faker::Lorem.question(word_count: 5) }
    # image { Faker::Avatar.image }
  end
end
