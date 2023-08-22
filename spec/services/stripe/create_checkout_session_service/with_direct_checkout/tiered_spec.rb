require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:acquisition_mode) { 'tiered' }
  let(:price_recurring_interval) { 'month' }
  context 'tiered' do
    it 'calls Stripe::Checkout::Session#create with mode payment' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('payment')
      end
      subject
    end

    it 'builds the right line items by picking up the right tiered price' do
    end
  end
end
