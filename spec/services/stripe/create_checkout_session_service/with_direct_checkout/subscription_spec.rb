require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:stripe_checkout_mode) { 'subscription' }
  let(:price_recurring_interval) { 'month' }
  context 'subscription' do
    it 'calls Stripe::Checkout::Session#create with mode subscription' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('subscription')
      end
      subject
    end

    it 'calls Stripe::Checkout::Session#create with subscription data' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:subscription_data]).to eq({ application_fee_percent: 7.5 })
      end
      subject
    end

    context 'with stripe invoicing' do
      let(:stripe_invoicing) { true }
      it 'calls Stripe::Checkout::Session#create stripe invoicing false has it is not possible in subscription mode' do
        expect(Stripe::Checkout::Session).to receive(:create) do |args|
          expect(args).not_to include(:invoice_creation)
        end
        subject
      end
    end
  end
end
