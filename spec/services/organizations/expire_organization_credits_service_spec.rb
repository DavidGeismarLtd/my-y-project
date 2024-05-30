# spec/services/organizations/expire_organization_credits_service_spec.rb

# geismar company_id 65e8481aa4d9961b5eb8a052
# geismar private key 908b601333724a86a687efb9ead10f57
require 'rails_helper'

RSpec.describe Organizations::ExpireOrganizationCreditsService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let(:product) { create(:product, account:) }
  let(:subscription) { create(:subscription, account:) }
  let(:quantity) { 5 }
  let!(:organization_credits) do
    create_list(:organization_credit, 10, status: :valid, organization:, product:, account:)
  end
  let(:service) do
    described_class.new(account:, organization_id: organization.id, product_id: product.id, subscription:, quantity:)
  end

  before do
    allow(::Subscriptions::FetchExpirationDateService).to receive(:call).and_return(Date.today)
  end

  describe '#call' do
    context 'when valid credits are more than quantity' do
      it 'expires the valid credits' do
        service.call
        expect(organization_credits.first(quantity).map(&:reload).map(&:status)).to all(eq('expired'))
      end

      it 'does not create a ForcedRevocationLink' do
        expect { service.call }.not_to change { ForcedRevocationLink.count }
      end
    end

    context 'when valid credits are less than quantity' do
      let(:quantity) { 15 }

      it 'expires the valid credits and creates a ForcedRevocationLink' do
        expect { service.call }.to change { ForcedRevocationLink.count }.by(1)
        expect(organization_credits.map(&:reload).map(&:status)).to all(eq('expired'))
        expect(ForcedRevocationLink.last.required_revocation_count).to eq(quantity - organization_credits.count)
      end
    end
  end
end
