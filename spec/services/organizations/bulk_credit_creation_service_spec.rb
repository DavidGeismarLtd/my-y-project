# spec/services/organizations/bulk_credit_creation_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::BulkCreditCreationService, type: :service do
  let(:organization_owner) { create(:user) } # Assuming User model has account and organization
  let(:product) { create(:product) }
  let(:quantity) { 5 }
  let(:payment_transaction) { create(:payment_transaction) } # Assuming PaymentTransaction model
  let(:subscription) { create(:subscription) } # Assuming Subscription model

  let(:service) do
    described_class.new(
      organization_owner:,
      product_id: product.id,
      quantity:,
      payment_transaction:,
      subscription:
    )
  end

  describe '#call' do
    it 'creates multiple organization credits' do
      expect { service.call }.to change { OrganizationCredit.count }.by(quantity)
    end

    it 'creates organization credits with correct attributes' do
      service.call
      created_credits = OrganizationCredit.last(quantity)

      expect(created_credits.map(&:account_id)).to all(eq(organization_owner.account.id))
      expect(created_credits.map(&:user_id)).to all(eq(organization_owner.id))
      expect(created_credits.map(&:product_id)).to all(eq(product.id))
      expect(created_credits.map(&:payment_transaction_id)).to all(eq(payment_transaction.id))
      expect(created_credits.map(&:organization_id)).to all(eq(organization_owner.organization.id))
      expect(created_credits.map(&:subscription_id)).to all(eq(subscription.id))
      expect(created_credits.map(&:kind)).to all(eq('product'))
    end
  end
end
