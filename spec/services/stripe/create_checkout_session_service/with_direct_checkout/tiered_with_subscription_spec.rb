require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:acquisition_mode) { 'tiered_with_subscription' }
  let(:price_recurring_interval) { 'month' }
  context 'subscription' do
    it 'calls Stripe::Checkout::Session#create with mode subscription' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('subscription')
      end
      subject
    end

    it 'uses the right stripe price' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:line_items].first[:price]).to eq('price_1LXyZKKKjaxwtHS65iAm8zHx')
      end
      subject
    end

    it 'calls Stripe::Checkout::Session#create with subscription data' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:subscription_data][:application_fee_percent]).to eq(7.5)
      end
      subject
    end
  end
end
