# == Schema Information
#
# Table name: organization_credits
#
#  id                                   :bigint           not null, primary key
#  absolute_expiration_date             :date
#  canceled_at                          :datetime
#  expired_at                           :datetime
#  relative_expiration_duration_in_days :integer
#  status                               :string           default("valid")
#  swappable                            :boolean          default(FALSE), not null
#  used_at                              :datetime
#  created_at                           :datetime         not null
#  updated_at                           :datetime         not null
#  account_id                           :bigint           not null
#  cancelation_event_id                 :bigint
#  invoice_id                           :bigint
#  organization_id                      :bigint           not null
#  payment_transaction_id               :bigint
#  product_id                           :bigint
#  registration_id                      :bigint
#  subscription_id                      :bigint
#
# Indexes
#
#  index_organization_credits_on_account_id              (account_id)
#  index_organization_credits_on_cancelation_event_id    (cancelation_event_id)
#  index_organization_credits_on_invoice_id              (invoice_id)
#  index_organization_credits_on_organization_id         (organization_id)
#  index_organization_credits_on_payment_transaction_id  (payment_transaction_id)
#  index_organization_credits_on_product_id              (product_id)
#  index_organization_credits_on_registration_id         (registration_id)
#  index_organization_credits_on_subscription_id         (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (cancelation_event_id => stripe_events.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
require 'rails_helper'

RSpec.describe OrganizationCredit, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let(:product) { create(:product, account:) }
  let(:payment_transaction) { create(:payment_transaction, account:) }
  let(:subscription) { create(:subscription, account:) }
  let(:cancelation_event) { create(:stripe_event, account:) }
  let(:organization_credit) { create(:organization_credit, organization:, product:, account:) }

  describe 'associations' do
    it { is_expected.to belong_to(:account) }
    it { is_expected.to belong_to(:organization) }
    it { is_expected.to belong_to(:product).optional }
    it { is_expected.to belong_to(:payment_transaction).optional }
    it { is_expected.to belong_to(:subscription).optional }
    it { is_expected.to belong_to(:cancelation_event).class_name('StripeEvent').optional }
    it { is_expected.to have_one(:registration) }
  end

  # my enums are not backed by integer values, do I need to test them ?
  # describe 'enums' do
  #   it { is_expected.to define_enum_for(:status).with_values(valid: 'valid', used: 'used', canceled: 'canceled', paused: 'paused').with_prefix(:status) }
  # end

  describe 'validations' do
    # you can add more specific validations here
    it 'has a valid factory' do
      expect(organization_credit).to be_valid
    end
  end
end
