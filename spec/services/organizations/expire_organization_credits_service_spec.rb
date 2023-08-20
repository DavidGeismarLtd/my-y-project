# spec/services/organizations/expire_organization_credits_service_spec.rb

require 'rails_helper'

RSpec.describe Organizations::ExpireOrganizationCreditsService, type: :service do
  let(:account) { create(:account) }
  let(:organization) { create(:organization) }
  let(:product) { create(:product) }
  let(:subscription) { create(:subscription, account:) }
  let(:quantity) { 5 }
  let!(:organization_credits) do
    create_list(:organization_credit, 10, status: :valid, organization:, product:)
  end
  let(:service) do
    described_class.new(account:, organization_id: organization.id, product_id: product.id, subscription:, quantity:)
  end

  describe '#call' do
    context 'when valid credits are more than quantity' do
      it 'expires the valid credits' do
        service.call
        expect(organization_credits.first(quantity).map(&:reload).map(&:status)).to all(eq('expired'))
      end

      it 'does not create a ForcedrevocationLink' do
        expect { service.call }.not_to change { ForcedrevocationLink.count }
      end
    end

    context 'when valid credits are less than quantity' do
      let(:quantity) { 15 }

      it 'expires the valid credits and creates a ForcedrevocationLink' do
        expect { service.call }.to change { ForcedrevocationLink.count }.by(1)
        expect(organization_credits.map(&:reload).map(&:status)).to all(eq('expired'))
        expect(ForcedrevocationLink.last.required_revocation_count).to eq(quantity - organization_credits.count)
      end
    end
  end
end
