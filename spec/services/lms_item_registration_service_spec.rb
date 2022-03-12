require 'rails_helper'

RSpec.describe LmsItemRegistrationService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { create(:user, :customer, account: account) }
    let(:product) { create(:product, account: account, learning_item: learning_item) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
    end
    let(:user_locale) { :en }
    let(:program) { create(:program, account: account) }

    subject do
      LmsItemRegistrationService.new(
        user_id: customer.id,
        learning_item_global_id: learning_item.to_global_id,
        payment_transaction_id: payment_transaction.id,
        product_id: product.id
      )
    end
    before do
      allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
      subject.perform
    end

    context 'item is a program' do
      let(:author) { create(:author, account: account) }
      let(:learning_item) { create(:program, author: author, account: account) }
      # TODO: registration should be associated to a session here and not a progrm
      it 'creates a new registration' do
        subject.perform
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.session.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
    context 'item is a session' do
      let(:author) { create(:author, account: account) }
      let(:program) { create(:program, author: author, account: account) }
      let(:learning_item) { create(:session, account: account, program: program) }
      it 'creates a new registration' do
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.session.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
    context 'item is a group' do
      let(:learning_item) { create(:group, account: account) }
      it 'creates a new registration' do
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
