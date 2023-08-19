require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorWizard::CheckSufficientBudgetForOperationService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:organization) { create(:organization, account:) }
  let!(:training_budget_transaction) do
    create(:training_budget_transaction, account:, organization:, total_cents: 1000)
  end
  let(:products) { create_list(:product, 3, default_price_without_tax_cents: 300, account:) }

  before do
    allow(Product).to receive(:sum_price_without_tax).and_return(products.sum(&:default_price_without_tax_cents))
  end

  describe '#call' do
    context 'when the total budget for operation is within the current total budget' do
      it 'returns true' do
        service = described_class.new(organization:, products:)
        expect(service.call).to eq(true)
      end
    end

    context 'when the total budget for operation exceeds the current total budget' do
      let(:expensive_products) { create_list(:product, 4, default_price_without_tax_cents: 300, account:) }

      before do
        allow(Product).to receive(:sum_price_without_tax).and_return(expensive_products.sum(&:default_price_without_tax_cents))
      end

      it 'returns false' do
        service = described_class.new(organization:, products: expensive_products)
        expect(service.call).to eq(false)
      end
    end
  end
end
