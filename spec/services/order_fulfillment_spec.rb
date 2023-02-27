require 'rails_helper'

RSpec.describe OrderFulfillment do
  describe '.call' do
    let(:account) { create(:account, :with_global_config) }
    let(:stripe_invoicing) { false }
    let!(:global_config) { create(:global_config, stripe_invoicing:, account:) }
    let(:billing_detail) do
      create(
        :billing_detail,
        account:,
        send_invoice_after_checkout:
      )
    end
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, account:) }
    let(:stripe_event) { create(:stripe_event, account:) }
    let(:payment_transaction) do
      create(
        :payment_transaction,
        account:,
        user:,
        stripe_event:,
        shop:
      )
    end

    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(InvoiceCreationJob).to receive(:perform_later).and_return(nil)
      allow(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).and_return(nil)
    end

    context 'Automatic invoicing is not activated' do
      let(:send_invoice_after_checkout) { false }
      it 'should not call InvoiceCreationJob' do
        billing_detail
        expect(InvoiceCreationJob).not_to receive(:perform_later)
        OrderFulfillment.call(payment_transaction:, user:)
      end
    end

    context 'Stripe invoicing is activated' do
      let(:send_invoice_after_checkout) { true }
      let(:stripe_invoicing) { true }
      it 'should not call InvoiceCreationJob even if send_invoice_after_checkout is true' do
        billing_detail
        expect(InvoiceCreationJob).not_to receive(:perform_later)
        OrderFulfillment.call(payment_transaction:, user:)
      end
    end

    context 'Automatic invoicing is activated' do
      let(:send_invoice_after_checkout) { true }
      it 'should call InvoiceCreationJob' do
        billing_detail
        expect(InvoiceCreationJob).to receive(:perform_later).with(payment_transaction.id)
        OrderFulfillment.call(payment_transaction:, user:)
      end
    end

    context 'when total discount is positive and an application fee has been taken' do
      it 'should refund part of the application fee' do
        pending
      end
    end
    context 'any time' do
      let(:send_invoice_after_checkout) { false }
      before do
        billing_detail
      end
      it 'should call IndividualLearners::CreateAndRegisterLearnerToLearningItemsService' do
        expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).with({
                                                                                                            customer: user,
                                                                                                            products_learning_items: kind_of(Array),
                                                                                                            locale: 'en',
                                                                                                            payment_transaction:
                                                                                                          })
        OrderFulfillment.call(payment_transaction:, user:)
      end
    end
  end
end
