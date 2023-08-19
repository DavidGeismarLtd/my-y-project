require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorsWizard::CheckSufficientCreditsForOperationService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let(:product) { create(:product, account:) }
  let(:requested_seats_count) { 5 }

  describe '#call' do
    context 'when the product is free' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(true)
      end

      it 'returns true' do
        service = described_class.new(organization:, product:,
                                      requested_seats_count:)
        expect(service.call).to eq(true)
      end
    end

    context 'when the product is not free and the organization has enough credits' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(false)
        allow(organization).to receive(:valid_credits_for).with(product).and_return(double(:relation, count: 5))
        allow(organization).to receive(:valid_universal_credits).and_return(double(:relation, count: 5))
      end

      it 'returns true' do
        service = described_class.new(organization:, product:,
                                      requested_seats_count:)
        expect(service.call).to eq(true)
      end
    end

    context 'when the product is not free and the organization does not have enough credits' do
      before do
        allow(product).to receive(:acquisition_mode_free?).and_return(false)
        allow(organization).to receive(:valid_credits_for).with(product).and_return(double(:relation, count: 2))
        allow(organization).to receive(:valid_universal_credits).and_return(double(:relation, count: 2))
      end

      it 'returns false' do
        service = described_class.new(organization:, product:,
                                      requested_seats_count:)
        expect(service.call).to eq(false)
      end
    end
  end
end
