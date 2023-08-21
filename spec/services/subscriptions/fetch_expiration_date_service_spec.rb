# spec/services/subscriptions/fetch_expiration_date_service_spec.rb

require 'rails_helper'

RSpec.describe Subscriptions::FetchExpirationDateService, type: :service do
  let(:account) { create(:account, :with_global_config) }
  let(:subscription) { create(:subscription, account:) }
  let(:service) { described_class.new(account:, subscription:) }

  before do
    allow(Stripe::BillingPortal::Configuration).to receive(:list).and_return(
      {
        data: [
          {
            features: {
              subscription_update: {
                prodration_behavior: update_policy
              }
            }
          }
        ]
      }
    )
  end

  describe '#call' do
    context 'when update policy is none' do
      let(:update_policy) { 'none' }

      it 'returns subscription end date of the billing cycle plus grace period' do
        grace_period = account.global_config.subscription_grace_period_in_days.days
        expected_date = subscription.current_period_end + grace_period
        expect(service.call).to eq expected_date
      end
    end

    context 'when update policy is not none' do
      let(:update_policy) { 'not none' }

      it 'returns today date plus grace period' do
        grace_period = account.global_config.subscription_grace_period_in_days.days
        expected_date = Date.today + grace_period
        expect(service.call).to eq expected_date
      end
    end
  end
end
