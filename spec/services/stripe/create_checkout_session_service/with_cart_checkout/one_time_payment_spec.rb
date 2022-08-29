require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  context 'one time payment' do
    it 'calls Stripe::Checkout::Session#create with mode payment' do
      expect(Stripe::Checkout::Session).to receive(:create).with(
        mode: 'payment'
      )
      subject
    end
  end
end
