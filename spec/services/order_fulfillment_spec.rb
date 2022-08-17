require 'rails_helper'

RSpec.describe OrderFulfillment do
  describe '.call' do
    let(:account) { create(:account, :with_global_config) }
    let(:billing_detail) do
      create(
        :billing_detail,
        account: account,
        send_invoice_after_checkout: send_invoice_after_checkout
      )
    end
    let(:shop) { create(:shop, account: account) }
    let(:user) { create(:user, account: account) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(
        :payment_transaction,
        account: account,
        user: user,
        stripe_event: stripe_event,
        shop: shop
      )
    end

    before do
      allow(InvoiceCreationJob).to receive(:perform_later).and_return(nil)
      allow(IndividualLearners::CreateAndRegisterCustomerToLearningItemsService).to receive(:call).and_return(nil)
    end

    context 'Automatic invoicing is not activated' do
      let(:send_invoice_after_checkout) { false }
      it 'should not call InvoiceCreationJob' do
        billing_detail
        OrderFulfillment.call(payment_transaction: payment_transaction, user: user)
      end
    end

    context 'Automatic invoicing is activated' do
      let(:send_invoice_after_checkout) { true }
      it 'should call InvoiceCreationJob' do
        billing_detail
        expect(InvoiceCreationJob).to receive(:perform_later).with('acct_1IsyEcKKjaxwtHS6', payment_transaction.id)
        OrderFulfillment.call(payment_transaction: payment_transaction, user: user)
      end
    end
    context 'any time' do
      let(:send_invoice_after_checkout) { false }
      before do
        billing_detail
      end
      it 'should call IndividualLearners::CreateAndRegisterCustomerToLearningItemsService' do
        expect(IndividualLearners::CreateAndRegisterCustomerToLearningItemsService).to receive(:call).with(
          customer: user,
          products_learning_items: [],
          locale: 'en',
          payment_transaction: payment_transaction
        )
        OrderFulfillment.call(payment_transaction: payment_transaction, user: user)
      end
    end
  end
end
