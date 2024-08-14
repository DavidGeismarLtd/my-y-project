require 'rails_helper'

RSpec.describe CheckoutService do
  let(:subject) do
    CheckoutService.new(
      user:,
      checkout_type: 'direct_buy',
      session:,
      account:
    )
  end
  let(:user) { nil }
  let(:account) { build_stubbed(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:session) { { "direct_buy_#{account.id}" => [{ 'product_id' => 1 }], "tenant_#{account.id}_currency" => 'EUR' } }
  before do
    allow_any_instance_of(described_class).to receive(:stripe_payment_mode).and_return('test')
  end
  describe '#stripe_session' do
    it 'should call Stripe::CreateCheckoutSessionService' do
      expect(Stripe::CreateCheckoutSessionService).to receive(:call).with({
                                                                            user:,
                                                                            cart: [{ product_id: 1 }],
                                                                            checkout_type: 'direct_buy',
                                                                            stripe_payment_mode: 'test',
                                                                            currency: 'EUR'
                                                                          })
      subject.stripe_session
    end
  end
  describe '#current_step' do
    context 'without user' do
      it 'should return sign up' do
        expect(subject.current_step).to eq(:sign_up)
      end
    end

    context 'with user' do
      let(:user) { build_stubbed(:user, account:) }
      it 'should return ready_to_checkout' do
        expect(subject.current_step).to eq(:ready_to_checkout)
      end
    end
  end
end
