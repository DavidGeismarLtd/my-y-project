#  id                     :bigint           not null, primary key
#  total_cents            :integer          default(0), not null
#  total_currency         :string           default("EUR"), not null
#  account_id             :bigint
#  organization_id        :bigint
#  payment_transaction_id :bigint
#
FactoryBot.define do
  factory :training_budget_transaction do
    association :organization
    association :account
    total_cents { 100 }
  end
end
