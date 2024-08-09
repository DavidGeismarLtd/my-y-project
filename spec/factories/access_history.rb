FactoryBot.define do
  factory :access_history do
    association :account
    registration { association :registration, account: }
    stripe_event { association :stripe_event, account: }

    status { 'granted' }
    rationale { 'credit_expiration' }

    trait :granted do
      status { 'granted' }
    end

    trait :revoked do
      status { 'revoked' }
    end

    trait :credit_expiration do
      rationale { 'credit_expiration' }
    end
  end
end
