require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorsWizard::CheckSufficientBudgetForOperationService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let!(:training_budget_transaction) do
    create(:training_budget_transaction, account:, organization:, total_cents: 1000)
  end
  let(:product) { create(:product, default_price_without_tax_cents: 500, account:) }

  describe '#call' do
    context 'when the total demanded budget for operation is within the current total budget' do
      let(:requested_seats_count) { 2 }
      it 'returns true' do
        service = described_class.new(organization:, product:,
                                      requested_seats_count:)
        expect(service.call).to eq(true)
      end
    end

    context 'when the total demanded budget for operation exceeds the current total budget' do
      let(:requested_seats_count) { 5 }
      it 'returns false' do
        service = described_class.new(organization:, product:,
                                      requested_seats_count:)
        expect(service.call).to eq(false)
      end
    end
  end
end
