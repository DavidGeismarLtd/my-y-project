require 'rails_helper'

RSpec.describe OrderFulfillment do
  describe '.call' do
    let(:stripe_invoicing) { false }
    let(:account) { create(:account) }
    let!(:global_config) { create(:global_config, account:, stripe_invoicing:) }
    let(:send_invoice_after_checkout) { false }
    let!(:billing_detail) do
      create(
        :billing_detail,
        account:,
        send_invoice_after_checkout:
      )
    end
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
      allow(InvoiceCreationJob).to receive(:perform_later).and_return(nil)
      allow(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call).and_return(nil)
    end

    let(:subject) { OrderFulfillment.call(payment_transaction:, user:) }

    context 'Automatic invoicing is not activated' do
      it 'should not call InvoiceCreationJob' do
        billing_detail
        expect(InvoiceCreationJob).not_to receive(:perform_later)
        subject
      end
    end

    context 'Stripe invoicing is activated' do
      let(:send_invoice_after_checkout) { true }
      let(:stripe_invoicing) { true }
      it 'should not call InvoiceCreationJob even if send_invoice_after_checkout is true' do
        billing_detail
        expect(InvoiceCreationJob).not_to receive(:perform_later)
        subject
      end
    end

    context 'Automatic invoicing is activated' do
      let(:send_invoice_after_checkout) { true }
      it 'should call InvoiceCreationJob' do
        billing_detail
        expect(InvoiceCreationJob).to receive(:perform_later).with(payment_transaction.id)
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
      before do
        billing_detail
      end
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
