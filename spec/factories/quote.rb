# == Schema Information
#
# Table name: quotes
#
#  id                   :bigint           not null, primary key
#  billable_type        :string
#  city                 :string
#  company_name         :string
#  country              :string
#  currency             :string
#  email                :string
#  expires_at           :datetime
#  first_name           :string
#  last_name            :string
#  line_1               :string
#  line_2               :string
#  number               :string
#  phone                :string
#  phone_number         :string
#  postal_code          :string
#  status               :string
#  stripe_data          :jsonb
#  subtotal_cents       :integer
#  tax_number           :string
#  total_cents          :integer
#  total_discount_cents :integer
#  total_tax_cents      :integer
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  billable_id          :bigint
#  stripe_quote_id      :string
#  user_id              :bigint
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#  index_quotes_on_billable    (billable_type,billable_id)
#  index_quotes_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :quote do
    association :account
    association :user
    phone { FFaker::PhoneNumber.phone_number }
    company_name { FFaker::Company.bs }
    line_1 { FFaker::Address.street_address }
    line_2 { FFaker::Address.street_name }
    city { FFaker::Address.city }
    country { FFaker::Address.country }
    email { FFaker::Internet.email }
    postal_code { FFaker::Address.uk_postcode }
    billable { user }

    trait :with_billable_organization do
      after(:build) do |quote|
        quote.billable = build(:organization, account: quote.account)
      end
    end
  end
end
