FactoryBot.define do
  factory :testimonial do
    association :account
    sequence(:human_id) { |n| "testimonial_#{n}" }
    content { FFaker::Quote.matz[0..195] }
    learner_full_name { FFaker::Name.name[0..20] }
    learner_title { FFaker::Company.profession[0..40] }
    # image { FFaker::Avatar.image }
  end
end
