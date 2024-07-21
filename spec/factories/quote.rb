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
    association :user
    association :account
    billable_kind { 'individual' }
    total_without_tax_cents { 1000 }
    total_discount_cents { 0 }
    total_tax_cents { 100 }
    total_with_tax_cents { 1200 }
    currency { 'eur' }
    from_city { 'london' }
    from_company_name { 'My company' }
    from_company_number { 'My company number' }
    from_country { 'France' }
    from_email { 'mycompany@gmail.com' }
    from_line_1 { 'address' }
    from_postal_code { '92200' }
    from_tax_number { '123456789' }
    number { 'ECO-1' }
    status { 'open' }
    to_city { 'Paris' }
    to_country { 'France' }
    to_email { 'customer@yunoo.io' }
    to_line_1 { 'address' }
    to_phone { '012389383838' }
    to_postal_code { 'W69LH' }
    to_tax_number { '67489932' }
    to_first_name { 'David' }
    to_last_name { 'GEISMAR' }
    billable { user }

    trait :with_billable_kind_company do
      billable_kind { 'company' }
    end

    trait :with_invoice do
      after(:create) do |quote|
        invoice = build(:invoice, account: quote.account, user: quote.user, billable: quote.billable, quote:)
        invoice.originator = quote
        invoice.save!
      end
    end

    trait :with_billable_organization do
      after(:build) do |quote|
        quote.billable = build(:organization, account: quote.account)
      end
    end
  end
end
