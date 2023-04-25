FactoryBot.define do
  factory :frequently_asked_question do
    association :account
    content { FFaker::Lorem.paragraphs(1).first }
    yunoo_title { FFaker::Lorem.words(5).join }
    # image { FFaker::Avatar.image }
  end
end
