FactoryBot.define do
  factory :testimonial do
    association :account
    sequence(:human_id) { |n| "testimonial_#{n}" }
    content { Faker::Quote.matz[0..195] }
    learner_full_name { Faker::Name.name[10..20] }
    learner_title { Faker::Company.profession[6..40] }
    # image { Faker::Avatar.image }
  end
end
