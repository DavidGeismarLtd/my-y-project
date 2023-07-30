FactoryBot.define do
  factory :access_history do
    association :account
    registration { create(:registration, account:) }
    stripe_event { create(:stripe_event, account:) }

    status { 'granted' }
    rationale { 'credit_expiration' }
  end
end
