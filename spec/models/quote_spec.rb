# == Schema Information
#
# Table name: quotes
#
#  id                                :bigint           not null, primary key
#  billable_kind                     :string           default("individual")
#  billable_type                     :string           not null
#  city                              :string
#  currency                          :string
#  expires_at                        :datetime
#  from_city                         :string
#  from_company_name                 :string
#  from_company_number               :string
#  from_country                      :string
#  from_email                        :string
#  from_line_1                       :string
#  from_line_2                       :string
#  from_postal_code                  :string
#  from_tax_number                   :string
#  number                            :string
#  phone_number                      :string
#  status                            :string           default("draft")
#  stripe_data                       :jsonb
#  subtotal_cents                    :integer
#  to_city                           :string
#  to_company_name                   :string
#  to_company_number                 :string
#  to_contact_email                  :string
#  to_contact_first_name             :string
#  to_contact_last_name              :string
#  to_contact_phone                  :string
#  to_country                        :string
#  to_email                          :string
#  to_first_name                     :string
#  to_full_name                      :string
#  to_last_name                      :string
#  to_line_1                         :string
#  to_line_2                         :string
#  to_phone                          :string           not null
#  to_postal_code                    :string
#  to_tax_number                     :string
#  total_cents                       :integer
#  total_discount_cents              :integer
#  total_tax_cents                   :integer
#  total_with_tax_and_discount_cents :integer          default(0), not null
#  total_with_tax_cents              :integer
#  total_without_tax_cents           :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  account_id                        :bigint           not null
#  billable_id                       :bigint           not null
#  stripe_quote_id                   :string
#  user_id                           :bigint           not null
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
require 'rails_helper'

RSpec.describe Quote, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:user) { create(:user, :customer, account:) }
  # Test associations
  it { should belong_to(:billable) }
  it { should belong_to(:user) }
  it { should have_one(:invoice).dependent(:destroy) }
  it { should have_one_attached(:pdf) }

  # Test validations
  it { should validate_presence_of(:phone) }
  # Uncomment these if these validations are active
  # it { should validate_presence_of(:first_name) }
  # it { should validate_presence_of(:last_name) }
  # it { should validate_presence_of(:email) }
  # it { should validate_presence_of(:company_name) }
  # it { should allow_value('test@example.com').for(:email) }

  # Test enum for status
  # it {
  #   should define_enum_for(:status).with_values(draft: 'draft', open: 'open', accepted: 'accepted',
  #                                               canceled: 'canceled')
  # }

  describe '#customer_full_name' do
    it 'returns the full name of the customer' do
      quote = build(:quote, first_name: 'John', last_name: 'Doe')
      expect(quote.customer_full_name).to eq('John Doe')
    end
  end

  describe '#update_billing_detail' do
    # Assuming there is a factory for billable
    let(:billable) { create(:user, account:) }
    let(:quote) { create(:quote, billable:, account:, user:) }

    # it 'creates a billing detail if none exists' do
    #   expect { quote.update_billing_detail(attributes_for(:billing_detail)) }
    #     .to change { billable.reload.billing_detail }.from(nil)
    # end

    it 'updates an existing billing detail' do
      existing_detail = create(:billing_detail, account:, billable: user)
      new_attributes = attributes_for(:billing_detail)
      quote.update_billing_detail(new_attributes)
      expect(billable.reload.billing_detail.attributes).to include(new_attributes.stringify_keys)
    end
  end

  # Additional tests for methods and behavior specific to the Quote model
end
