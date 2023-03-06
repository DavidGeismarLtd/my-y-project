require 'rails_helper'

RSpec.describe CheckoutService do
  describe '#stripe_session' do
    it 'should call Stripe::CreateCheckoutSessionService' do
      expect(Stripe::CreateCheckoutSessionService).to receive(:call).with({

      })
    end
  end
  describe '#step' do
    context 'without user' do
      it 'should return sign up' do
        expect(subject.step).to eq(:sign_up)
      end
    end

    context 'with user' do
      it 'should return ready_to_checkout' do
        expect(subject.step).to eq(:ready_to_checkout)
      end
    end
  end
end
