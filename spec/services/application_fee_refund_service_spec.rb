require 'rails_helper'

RSpec.describe ApplicationFeeRefundService do
  describe '.call' do
    let(:account) do
      create(
        :account,
        :with_global_config,
        :with_default_currency_eur, :with_default_language_fr
      )
    end
    let(:stripe_payment_intent) do
      build(
        :stripe_payment_intent,
        charges: {
          'data' => [{ 'application_fee' => 1234, application_fee_amount: 60 }]
        }
      ).to_h
    end
    let(:stripe_checkout_session) do
      build(
        :stripe_checkout_session,
        total_details: { 'amount_discount' => 50 },
        amount_subtotal: 500
      ).to_h
    end
    let(:payment_transaction) do
      create(:payment_transaction, account:, stripe_payment_intent:, stripe_checkout_session:)
    end
    let(:application_fee_refund) do
      {
        'id' => 'fr_1Lrg3f2HceVT1qkMNE31DFBR',
        'fee' => 'fee_1Lrg3c2HceVT1qkMhXtgEp5n',
        'amount' => 200,
        'object' => 'fee_refund',
        'created' => 1_665_485_495,
        'currency' => 'eur',
        'metadata' => {},
        'balance_transaction' => 'txn_1Lrg3gFtDFJcpi8qwuOSk4Pp'
      }
    end

    subject do
      ApplicationFeeRefundService.call(payment_transaction:)
    end

    before do
      allow(Stripe::ApplicationFee).to receive(:create_refund).and_return(application_fee_refund)
    end

    it 'should create a refund for the application fee of the difference between the perceived application fee and the actual application fee' do
      allow_any_instance_of(described_class).to receive(:actual_application_fee).and_return(30)
      expect(Stripe::ApplicationFee).to receive(:create_refund).with(
        1234,
        { amount: 30 },
        anything
      )
      subject
    end

    it 'should raise an error if the application fee if the refund of the application fee is negative' do
      allow_any_instance_of(described_class).to receive(:actual_application_fee).and_return(70)
      expect(Sentry).to receive(:capture_exception).with(instance_of(ApplicationFeeRefundService::NegativeRefundApplicationFeeAmountError))
      subject
    end
  end
end
