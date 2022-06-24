require 'rails_helper'

RSpec.describe Organizations::CreditsCreationService do
  let(:account) { create(:account, :with_global_config, human_name: 'bruv') }
  let(:organization) { create(:organization, account: account) }
  let(:organization_owner) { create(:organization_owner, organization: organization, account: account) }
  let(:product_1) { create(:product_1, account: account) }
  let(:product_2) { create(:product_2, account: account) }
  let(:program_1) { create(:program_1, account: account) }
  let(:program_2) { create(:program_2, account: account) }
  let(:payment_transaction) { create(:payment_transaction, account: account) }
  let(:locale) { 'fr' }
  subject do
    Organizations::CreditsCreationService.call(
      organization_owner_id: organization_owner.id,
      products_learning_items: products_learning_items,
      locale: locale,
      payment_transaction_id: payment_transaction.id
    )
  end
  context 'with one product_learning_item' do
    let(:products_learning_items) do
      [
        {
          product_id: product_1.id,
          learning_item_global_id: program_1.id
        }
      ]
    end

    it 'increments the credit collection by 1' do
      expect(subject).to change { OrganizationCredit.count }.by(1)
    end
    it 'inserts one credit with the correct data' do
      subject
      credit = OrganizationCredit.last
      expect(credit.account_id).to eq(account.id)
      expect(credit.user_id).to eq(organization_owner.id)
      expect(credit.product_id).to eq(product_1.id)
      expect(credit.payment_transaction_id).to eq(organization.id)
      expect(credit.organization_id).to eq(payment_transaction.id)
    end
  end

  context 'with two product_learning_item' do
    let(:products_learning_items) do
      [
        {
          product_id: product_1.id,
          learning_item_global_id: program_1.id
        },
        {
          product_id: product_2.id,
          learning_item_global_id: program_2.id
        }
      ]
    end
    it 'inserts two credits with the correct data' do
      expect(subject).to change { OrganizationCredit.count }.by(2)
    end
  end
end
