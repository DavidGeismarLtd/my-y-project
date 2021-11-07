# == Schema Information
#
# Table name: plans_subscriptions
#
#  id                  :bigint           not null, primary key
#  gcl_links           :jsonb
#  status              :string           default("active")
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  gcl_mandate_id      :string
#  gcl_subscription_id :string
#  plan_id             :bigint           not null
#
# Indexes
#
#  index_plans_subscriptions_on_account_id  (account_id)
#  index_plans_subscriptions_on_plan_id     (plan_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (plan_id => plans.id)
#
FactoryBot.define do
  factory :plans_subscription do
    association :plan
    association :account
    trait :active do
      status { 'active' }
    end
  end
end
