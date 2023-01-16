FactoryBot.define do
  factory :payment_transaction do
    association :account
    user { create(:user, account:) }
    shop { create(:shop, account:) }
    stripe_payment_intent { build(:stripe_payment_intent, account:).to_h.as_json }
    stripe_event { create(:stripe_event, account:) }
    total_with_tax { 100_000 }
    total_without_tax { 80_000 }
    total_discount { 10_000 }
    total_tax { 10_000 }
    stripe_checkout_session { build(:stripe_checkout_session).to_h.as_json }
  end
end
