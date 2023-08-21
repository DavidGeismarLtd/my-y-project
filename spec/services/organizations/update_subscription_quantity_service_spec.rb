# spec/services/organizations/update_subscription_quantity_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::UpdateSubscriptionQuantityService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:subscription) { create(:subscription, account:) }
  let(:product) { create(:product, account:) }
  let(:quantity_update_value) { 5 }
  let(:locale) { 'en' }

  let(:service) do
    described_class.new(
      subscription:,
      locale:,
      quantity_update_value:,
      product_id: product.id
    )
  end

  describe '#call' do
    context 'when quantity_update_value is positive' do
      it 'calls BulkCreditCreationService' do
        expect(Organizations::BulkCreditCreationService).to receive(:call).with(
          product_id: product.id,
          organization_owner: subscription.user,
          quantity: quantity_update_value,
          payment_transaction: nil,
          subscription:
        )
        service.call
      end
    end

    context 'when quantity_update_value is negative' do
      let(:quantity_update_value) { -5 }

      it 'calls ExpireOrganizationCreditsService' do
        expect(Organizations::ExpireOrganizationCreditsService).to receive(:call).with(
          organization_id: subscription.user.organization_id,
          product_id: product.id,
          quantity: quantity_update_value.abs,
          account: subscription.account,
          subscription:
        )
        service.call
      end
    end

    context 'when quantity_update_value is zero' do
      let(:quantity_update_value) { 0 }

      it 'does not call BulkCreditCreationService' do
        expect(Organizations::BulkCreditCreationService).not_to receive(:call)
        service.call
      end

      it 'does not call ExpireOrganizationCreditsService' do
        expect(Organizations::ExpireOrganizationCreditsService).not_to receive(:call)
        service.call
      end
    end
  end
end
