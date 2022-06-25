require 'rails_helper'

RSpec.describe Organizations::CreditsCreationService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account: account) }
  let(:organization_owner) { create(:organization_owner, organization: organization, account: account) }
  let(:product1) { create(:product, account: account) }
  let(:product2) { create(:product, account: account) }
  let(:program1) { create(:program, account: account) }
  let(:program2) { create(:program, account: account) }
  let(:shop) { create(:shop, account: account) }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:payment_transaction) do
    create(
      :payment_transaction,
      account: account,
      user: organization_owner,
      shop: shop,
      stripe_event: stripe_event
    )
  end
  let(:locale) { 'fr' }
  subject do
    Organizations::CreditsCreationService.call(
      organization_owner_id: organization_owner.id,
      products_learning_items: products_learning_items,
      locale: locale,
      payment_transaction_id: payment_transaction.id
    )
  end
  context 'with one product_learning_item quantity 1' do
    let(:products_learning_items) do
      [
        {
          product_id: product1.id,
          learning_item_global_id: program1.id,
          quantity: 1
        }
      ]
    end

    it 'increments the credit collection by 1' do
      expect { subject }.to change { OrganizationCredit.count }.by(1)
    end
    it 'inserts one credit with the correct data' do
      subject
      credit = OrganizationCredit.last
      expect(credit.account_id).to eq(account.id)
      expect(credit.user_id).to eq(organization_owner.id)
      expect(credit.product_id).to eq(product1.id)
      expect(credit.payment_transaction_id).to eq(organization.id)
      expect(credit.organization_id).to eq(payment_transaction.id)
    end
  end

  context 'with one product_learning_item quantity 2' do
    let(:products_learning_items) do
      [
        {
          product_id: product1.id,
          learning_item_global_id: program1.id,
          quantity: 2
        }
      ]
    end

    it 'increments the credit collection by 1' do
      expect { subject }.to change { OrganizationCredit.count }.by(2)
    end
  end

  context 'with two product_learning_item quantity 1' do
    let(:products_learning_items) do
      [
        {
          product_id: product1.id,
          learning_item_global_id: program1.id,
          quantity: 1
        },
        {
          product_id: product2.id,
          learning_item_global_id: program2.id,
          quantity: 1
        }
      ]
    end
    it 'inserts two credits with the correct data' do
      expect { subject }.to change { OrganizationCredit.count }.by(2)
    end
  end

  context 'with two product_learning_item quantity 2' do
    let(:products_learning_items) do
      [
        {
          product_id: product1.id,
          learning_item_global_id: program1.id,
          quantity: 2
        },
        {
          product_id: product2.id,
          learning_item_global_id: program2.id,
          quantity: 2
        }
      ]
    end
    it 'inserts two credits with the correct data' do
      expect { subject }.to change { OrganizationCredit.count }.by(4)
    end
  end
end
