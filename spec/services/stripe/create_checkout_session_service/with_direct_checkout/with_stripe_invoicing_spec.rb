require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:stripe_checkout_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  let(:stripe_invoicing) { true }
  context 'with stripe invoicing' do
    it 'calls Stripe::Checkout::Session#create stripe invoicing enabled' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:invoice_creation]).to eq({ enabled: true })
      end
      subject
    end
  end
end
