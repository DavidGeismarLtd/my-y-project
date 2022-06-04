require 'rails_helper'

RSpec.describe Stripe::YunooExceptions::HandleInvalidRequestErrorMessageService do
  describe '.call' do
    subject do
      Stripe::YunooExceptions::HandleInvalidRequestErrorMessageService.call(
        message
      )
    end
    context 'MISMATCH_KEY_ERROR_MESSAGE' do
      let(:message) do
        'was a test account created with a testmode key, and therefore can only be used with testmode keys.'
      end
      it 'returns the live_key_for_test_account_mismatch error message' do
        expect(subject).to eq(
          I18n.t('checkout.errors.stripe.live_key_for_test_account_mismatch')
        )
      end
    end
    context 'LIVEMODE_KEY_FOR_TEST_MODE_OBJECT_ERROR_MESSAGE' do
      let(:message) { 'a similar object exists in test mode, but a live mode key was used to make this request.' }
      it 'returns the live_key_for_test_user_mismatch error message' do
        expect(subject).to eq(
          I18n.t('checkout.errors.stripe.live_key_for_test_user_mismatch')
        )
      end
    end
    context 'CART_TOTAL_AMOUNT_EXCEED_ERROR_MESSAFE' do
      let(:message) do
        "The Checkout Session's total amount due must be no more than €10,000.00 EUR for the provided payment method types."
      end
      it 'returns the live_key_for_test_user_mismatch error message' do
        expect(subject).to eq(
          I18n.t('checkout.errors.stripe.cart_total_max_amount_exceeded')
        )
      end
    end

    context 'Any other message' do
      let(:message) { 'hello world' }

      it 'forwards the message' do
        expect(subject).to include(
          'hello world'
        )
      end
    end
  end
end
