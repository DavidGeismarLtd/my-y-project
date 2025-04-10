require 'rails_helper'

RSpec.describe OrderFulfillmentService do
  describe '.call' do
    let(:invoicing_service) { 'yunoo' }
    let(:account) { create(:account, :with_global_config, invoicing_service:) }
    let(:stripe_checkout_session) do
      build(:stripe_checkout_session)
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
        stripe_checkout_session: stripe_checkout_session.to_h.as_json,
        shop:
      )
    end

    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(::Yunoo::CreateInvoiceFromPaymentTransactionJob).to receive(:perform_later).and_return(nil)
      allow(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).and_return(nil)
      allow(Stripe::ReconcileProductsLearningItemsService).to receive(:call).and_return([
        {
          product_id: 1,
          quantity: 1,
          learning_item_global_id: 'learning_item_global_id',
        }
      ])

    end

    let(:subject) { OrderFulfillmentService.call(payment_transaction:, user:) }

    context 'Automatic invoicing is not activated' do
      before do
        account.global_config.update(billing_details_send_invoice_after_checkout: false)
      end
      it 'should not call ::Yunoo::CreateInvoiceFromPaymentTransactionJob' do
        expect(::Yunoo::CreateInvoiceFromPaymentTransactionJob).not_to receive(:perform_later)
        subject
      end
    end

    context 'Automatic invoicing is activated' do
      before do
        account.global_config.update(billing_details_send_invoice_after_checkout: true)
      end
      it 'should call ::Yunoo::CreateInvoiceFromPaymentTransactionJob' do
        expect(::Yunoo::CreateInvoiceFromPaymentTransactionJob).to receive(:perform_later).with(payment_transaction.id)
        subject
      end
    end

    context 'when subscription is present' do
      let(:stripe_checkout_session) do
        build(:stripe_checkout_session, :with_subscription)
      end
    end

    context 'when total discount is positive and an application fee has been taken' do
      let(:stripe_checkout_session) do
        build(
          :stripe_checkout_session,
          total_details: { 'amount_discount' => 50 }
        )
      end
      it 'should refund part of the application fee' do
        expect(ApplicationFeeRefundService).to receive(:call).with(payment_transaction:)
        subject
      end
    end
    context 'any time' do
      it 'should call IndividualLearners::CreateAndRegisterLearnerToLearningItemsService' do
        expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).with(
                                                                                                            learner: user,
                                                                                                            products_learning_items: [
                                                                                                              {
                                                                                                                product_id: 1,
                                                                                                                quantity: 1,
                                                                                                                learning_item_global_id: 'learning_item_global_id',
                                                                                                              }
                                                                                                            ],
                                                                                                            locale: 'en',
                                                                                                            payment_transaction:,
                                                                                                            registration_request: nil,
                                                                                                            rationale: "item_purchased",
                                                                                                            subscription: nil
                                                                                                          )
        subject
      end
    end
  end
end
