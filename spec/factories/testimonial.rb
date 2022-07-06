FactoryBot.define do
  factory :testimonial do
    association :account
    sequence(:human_id) { |n| "testimonial_#{n}" }
    content { Faker::Quote.matz[0..195] }
    learner_full_name { Faker::Name.name[0..20] }
    learner_title { Faker::Company.profession[0..40] }
    # image { Faker::Avatar.image }
  end
end
