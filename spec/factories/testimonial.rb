FactoryBot.define do
  factory :testimonial do
    association :account
    sequence(:identifier) { |n| "testimonial_#{n}" }
    content { FFaker::Lorem.sentences(1).join }
    learner_full_name { FFaker::Name.name[0..20] }
    learner_title { FFaker::Lorem.words(3).join }
    # image { FFaker::Avatar.image }
  end
end
