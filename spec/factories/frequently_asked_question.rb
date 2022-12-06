FactoryBot.define do
  factory :frequently_asked_question do
    association :account
    content { FFaker::Lorem.paragraphs(number: 1).first }
    yunoo_title { FFaker::Lorem.question(word_count: 5) }
    # image { FFaker::Avatar.image }
  end
end
