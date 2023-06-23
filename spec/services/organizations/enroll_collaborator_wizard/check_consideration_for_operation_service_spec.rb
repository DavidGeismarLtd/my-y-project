require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorWizard::CheckConsiderationForOperationService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:organization) do
      create(:organization, account:, management_mode:)
    end
    let(:product) { create(:product, account:, default_price_without_tax_cents: 100, stripe_checkout_mode: 'payment') }
    let(:products) do
      [product]
    end
    let(:subject) do
      described_class.call(
        organization:,
        products:
      )
    end
    context 'organization is managed with budget' do
      let(:management_mode) { 'budget' }
      context 'with enough budget for the operation' do
        it 'should return true' do
          create(:training_budget_transaction, total_cents: 300, organization:, account:)
          expect(subject).to be(true)
        end
      end
      context 'with enough budget for the operation' do
        it 'should return false' do
          create(:training_budget_transaction, total_cents: 50, organization:, account:)
          expect(subject).to be(false)
        end
      end
    end

    context 'organization is managed with credits' do
      let(:management_mode) { 'buy' }
      context 'with enough credit for the operation' do
        let!(:organization_credit) { create(:organization_credit, account:, product:, organization:) }
        it 'should return true' do
          expect(subject).to be(true)
        end
      end
      context 'without enough credit for the operation' do
        it 'should return false' do
          expect(subject).to be(false)
        end
      end
    end
  end
end
