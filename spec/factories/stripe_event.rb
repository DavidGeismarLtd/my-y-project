FactoryBot.define do
  factory :stripe_event do
    association :account
    data { {} }
    sequence(:stripe_event_id) { |n| "evt_1KTGiSKKjaxwtHS6k7yxG#{n}" }
  end
  trait :cancelation_event do
  end
end
