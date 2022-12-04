require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:stripe_checkout_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  context 'one time payment' do
    it 'calls Stripe::Checkout::Session#create with mode payment' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('payment')
      end
      subject
    end
  end
end
