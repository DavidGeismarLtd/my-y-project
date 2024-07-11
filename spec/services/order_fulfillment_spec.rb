require 'rails_helper'

RSpec.describe OrderFulfillment do
  describe '.call' do
    let(:yunoo_invoicing_active) { false }
    let(:account) { create(:account) }
    let!(:global_config) { create(:global_config, account:) }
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
      allow(account).to receive(:yunoo_invoicing_active?).and_return(yunoo_invoicing_active)
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(::Yunoo::CreateInvoiceFromPaymentTransactionJob).to receive(:perform_later).and_return(nil)
      allow(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).and_return(nil)
    end

    let(:subject) { OrderFulfillment.call(payment_transaction:, user:) }

    context 'Automatic invoicing is not activated' do
      let(:yunoo_invoicing_active) { false }
      it 'should not call ::Yunoo::CreateInvoiceFromPaymentTransactionJob' do
        expect(::Yunoo::CreateInvoiceFromPaymentTransactionJob).not_to receive(:perform_later)
        subject
      end
    end

    context 'Automatic invoicing is activated' do
      let(:yunoo_invoicing_active) { true }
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
        expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).with({
                                                                                                            learner: user,
                                                                                                            products_learning_items: kind_of(Array),
                                                                                                            locale: 'en',
                                                                                                            payment_transaction:,
                                                                                                            subscription: nil
                                                                                                          })
        subject
      end
    end
  end
end
