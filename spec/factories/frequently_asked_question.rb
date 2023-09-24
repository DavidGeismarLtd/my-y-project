FactoryBot.define do
  factory :frequently_asked_question do
    sequence(:identifier) { |n| "faq_#{n}" }
    association :account
    content { FFaker::Lorem.paragraphs(1).first }
    yunoo_title { FFaker::Lorem.words(5).join }
    # image { FFaker::Avatar.image }
  end
end
