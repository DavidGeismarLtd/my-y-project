# spec/services/organizations/bulk_credit_creation_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::BulkCreditCreationService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  # Assuming User model has account and organization
  let(:organization) do
    create(:organization, :with_organization_owner, account:)
  end
  let(:product) { create(:product, account:) }
  let(:quantity) { 5 }
  let(:payment_transaction) { create(:payment_transaction, account:) } # Assuming PaymentTransaction model
  let(:subscription) { create(:subscription, account:) } # Assuming Subscription model

  let(:service) do
    described_class.new(
      organization_owner: organization.organization_owner,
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

      expect(created_credits.map(&:account_id)).to all(eq(account.id))
      expect(created_credits.map(&:user_id)).to all(eq(organization.organization_owner.id))
      expect(created_credits.map(&:product_id)).to all(eq(product.id))
      expect(created_credits.map(&:payment_transaction_id)).to all(eq(payment_transaction.id))
      expect(created_credits.map(&:organization_id)).to all(eq(organization.id))
      expect(created_credits.map(&:subscription_id)).to all(eq(subscription.id))
      expect(created_credits.map(&:kind)).to all(eq('product'))
    end
  end
end
