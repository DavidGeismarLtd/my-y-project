require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  context 'subscription' do
    it 'calls Stripe::Checkout::Session#create with mode subscription' do
      expect(Stripe::Checkout::Session).to receive(:create).with(
        mode: 'subscription'
      )
      subject
    end

    it 'calls Stripe::Checkout::Session#create with subscription data' do
      expect(Stripe::Checkout::Session).to receive(:create).with(
        subscription_data: {
          application_fee_percent: 7.5
        }
      )
      subject
    end
  end
end
