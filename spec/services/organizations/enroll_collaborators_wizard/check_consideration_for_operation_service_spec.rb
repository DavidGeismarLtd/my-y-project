require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorsWizard::CheckConsiderationForOperationService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let(:product) { create(:product, account:) }
  let(:collaborator_ids) { Array.new(5) { rand(100) } }

  describe '#call' do
    context 'when the product is free' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(true)
      end

      it 'returns true' do
        service = described_class.new(organization:, collaborator_ids:, product:)
        expect(service.call).to eq(true)
      end
    end

    context 'when the product is not free and the organization management mode is budget' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(false)
        allow(organization).to receive(:management_mode_budget?).and_return(true)
        allow(Organizations::EnrollCollaboratorsWizard::CheckSufficientBudgetForOperationService)
          .to receive(:call).and_return(true)
      end

      it 'returns the result of CheckSufficientBudgetForOperationService' do
        service = described_class.new(organization:, collaborator_ids:, product:)
        expect(Organizations::EnrollCollaboratorsWizard::CheckSufficientBudgetForOperationService).to receive(:call).with(
          organization:, requested_seats_count: 5, product:
        )
        expect(service.call).to eq(true)
      end
    end

    context 'when the product is not free and the organization management mode is buy' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(false)
        allow(organization).to receive(:management_mode_budget?).and_return(false)
        allow(organization).to receive(:management_mode_buy?).and_return(true)
        allow(Organizations::EnrollCollaboratorsWizard::CheckSufficientCreditsForOperationService)
          .to receive(:call).and_return(true)
      end

      it 'returns the result of CheckSufficientCreditsForOperationService' do
        service = described_class.new(organization:, collaborator_ids:, product:)
        expect(Organizations::EnrollCollaboratorsWizard::CheckSufficientCreditsForOperationService).to receive(:call).with(
          organization:, requested_seats_count: 5, product:
        )
        expect(service.call).to eq(true)
      end
    end

    context 'when the product is not free and the organization management mode is unexpected' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(false)
        allow(organization).to receive(:management_mode_budget?).and_return(false)
        allow(organization).to receive(:management_mode_buy?).and_return(false)
      end

      it 'raises an error' do
        service = described_class.new(organization:, collaborator_ids:, product:)
        expect { service.call }.to raise_error("Unexpected or nil management mode for #{organization}")
      end
    end
  end
end
