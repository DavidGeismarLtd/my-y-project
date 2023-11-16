require 'rails_helper'

RSpec.describe Organizations::FetchConsiderationForOperationService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:product) { create(:product, account:, default_price_without_tax_cents:) }
  let(:organization) do
    create(
      :organization,
      :with_organization_owner,
      account:,
      management_mode: organization_management_mode
    )
  end
  let(:collaborator) { create(:collaborator, account:) }
  let(:program) { create(:three_sixty_learning_program, account:) }

  subject do
    Organizations::FetchConsiderationForOperationService.call(
      organization:,
      collaborator:,
      product:,
      learning_item: program
    )
  end

  context 'with organization managed with budget' do
    let(:organization_management_mode) { 'budget' }
    let!(:training_budget_transaction) do
      create(
        :training_budget_transaction,
        organization:,
        account:,
        total_cents: training_budget_transaction_total_cents
      )
    end

    context 'with free product' do
      let(:training_budget_transaction_total_cents) { 0 }
      let(:product) { create(:product, :free, account:) }
      it 'returns {}' do
        expect(subject).to eq({})
      end
    end
    context 'with enough training budget' do
      let(:default_price_without_tax_cents) { 100 }
      let(:training_budget_transaction_total_cents) { 200 }
      it 'returns a training budget negative training budget transaction' do
        result_training_budget_transaction = subject[:training_budget_transaction]
        expect(result_training_budget_transaction.total_cents).to eq(-100)
        expect(result_training_budget_transaction.account).to eq(account)
        expect(result_training_budget_transaction.organization).to eq(organization)
        # remove currency
      end
    end
    context 'with unsufficient training budget' do
      let(:default_price_without_tax_cents) { 200 }
      let(:training_budget_transaction_total_cents) { 100 }
      it 'raises InsufficientCreditOrBudgetErrorForOperation' do
        expect { subject }.to raise_error(
          Exceptions::InsufficientCreditOrBudgetErrorForOperation,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end
  end

  context 'with organization managed with buy' do
    let(:organization_management_mode) { 'buy' }
    let(:default_price_without_tax_cents) { 100 }
    let(:shop) { create(:shop, account:) }
    let(:stripe_event) { create(:stripe_event, account:) }
    let(:payment_transaction) do
      create(
        :payment_transaction,
        account:,
        user: collaborator,
        shop:,
        stripe_event:
      )
    end
    let!(:organization_credit) do
      create(
        :organization_credit,
        account:,
        organization:,
        product:,
        payment_transaction:
      )
    end
    it 'updates the valid credit to used' do
      subject
      expect(organization_credit.reload.status).to eq('used')
    end
    it 'returns a used credit' do
      expect(subject).to eq({
                              organization_credit:
                            })
    end
    context 'with free product' do
      let(:product) { create(:product, :free, account:) }
      it 'returns {}' do
        expect(subject).to eq({})
      end
    end
  end
end
