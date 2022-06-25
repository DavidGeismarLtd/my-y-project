require 'rails_helper'

RSpec.describe Organizations::FetchConsiderationForOperationService do
  let(:account) { create(:account, :with_global_config) }
  let(:product) { create(:product, account: account, price_cents: product_price_cents) }
  let(:product_id) { product.id }
  let(:organization) { create(:organization, account: account) }
  let(:organization_id) { organization.id }
  let(:collaborator) { create(:collaborator, account: account) }
  let(:collaborator_id) { collaborator.id }
  let(:program) { create(:program, account: account) }
  let(:learning_item_global_id) { program.to_global_id }

  subject do
    Organizations::FetchConsiderationForOperationService.call(
      organization_id: organization_id,
      collaborator_id: collaborator_id,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    )
  end

  context 'with free product' do
    let(:product) { create(:product, :free, account: account) }
    it 'returns {}' do
      expect(subject).to eq({})
    end
  end

  context 'with organization with training budget' do
    let!(:training_budget_transaction) do
      create(
        :training_budget_transaction,
        organization: organization,
        account: account,
        total_cents: training_budget_transaction_total_cents
      )
    end
    context 'with enough training budget' do
      let(:product_price_cents) { 100 }
      let(:training_budget_transaction_total_cents) { 200 }
      it 'returns a training budget negative training budget transaction' do
        result_training_budget_transaction = subject[:training_budget_transaction]
        expect(result_training_budget_transaction.total_cents).to eq(-100)
        expect(result_training_budget_transaction.account_id).to eq(account.id)
        expect(result_training_budget_transaction.organization_id).to eq(organization_id)
        # remove currency
      end
    end
    context 'with unsufficient training budget' do
      let(:product_price_cents) { 200 }
      let(:training_budget_transaction_total_cents) { 100 }
      it 'raises InsufficientCreditOrBudgetErrorForOperation' do
        expect { subject }.to raise_error(
          Exceptions::InsufficientCreditOrBudgetErrorForOperation,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end
  end

  context 'with organization with valid credits' do
    let(:product_price_cents) { 100 }
    let(:shop) { create(:shop, account: account) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(
        :payment_transaction,
        account: account,
        user: collaborator,
        shop: shop,
        stripe_event: stripe_event
      )
    end
    let!(:organization_credit) do
      create(
        :organization_credit,
        account: account,
        organization: organization,
        product: product,
        payment_transaction: payment_transaction
      )
    end
    it 'updates the valid credit to used' do
      subject
      expect(organization_credit.reload.status).to eq('used')
    end
    it 'returns a used credit' do
      expect(subject).to eq({
                              organization_credit: organization_credit
                            })
    end
  end

  context 'with organization with no credit and no budget' do
    let(:product_price_cents) { 100 }
    it 'raises InsufficientCreditOrBudgetErrorForOperation' do
      expect { subject }.to raise_error(
        Exceptions::InsufficientCreditOrBudgetErrorForOperation,
        I18n.t('errors.unsufficient_credit_or_budget')
      )
    end
  end
end
