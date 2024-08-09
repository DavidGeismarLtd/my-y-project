# frozen_string_literal: true

# == Schema Information
#
# Table name: billing_details
#
#  id                          :bigint           not null, primary key
#  billable_kind               :string           default("individual")
#  city                        :string
#  company_name                :string
#  company_number              :string
#  contact_email               :string
#  contact_first_name          :string
#  contact_last_name           :string
#  contact_phone               :string
#  country                     :string
#  current_increment           :integer          default(0)
#  email                       :string
#  first_name                  :string
#  invoice_prefix              :string
#  last_name                   :string
#  line_1                      :string
#  line_2                      :string
#  name                        :string
#  phone                       :string
#  postal_code                 :string
#  send_invoice_after_checkout :boolean          default(FALSE), not null
#  tax_number                  :string
#  created_at                  :datetime         not null
#  updated_at                  :datetime         not null
#  account_id                  :bigint           not null
#  organization_id             :bigint
#  user_id                     :bigint
#
# Indexes
#
#  index_billing_details_on_account_id       (account_id)
#  index_billing_details_on_organization_id  (organization_id)
#  index_billing_details_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
FactoryBot.define do
  factory :billing_detail do
    association :account
    send_invoice_after_checkout { false }
    contact_email { FFaker::Internet.email }
    contact_first_name { FFaker::Name.first_name }
    contact_last_name { FFaker::Name.last_name }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    contact_phone { FFaker::PhoneNumber.phone_number }
    company_name { FFaker::Company.bs }
    line_1 { FFaker::Address.street_address }
    line_2 { FFaker::Address.street_name }
    city { FFaker::Address.city }
    country { FFaker::Address.country }
    email { FFaker::Internet.email }
    postal_code { FFaker::Address.uk_postcode }
    company_number { '12345678' }
    tax_number { 'TAX123456789' }
    invoice_prefix { 'ECO' }
    current_increment { 0 }

    trait :company do
      billable_kind { 'company' }
    end

    trait :individual do
      billable_kind { 'individual' }
    end

    trait :with_billable_customer do
      association :billable, account:, factory: :customer
    end

    trait :with_billable_organization do
      association :billable, account:, factory: :organization
    end
  end
end
