require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'cart' }
  let(:acquisition_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  context 'one time payment' do
    it 'calls Stripe::Checkout::Session#create with mode payment' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:mode]).to eq('payment')
      end
      subject
    end
  end

  context 'with stripe invoicing' do
    let(:invoicing_service) { 'stripe' }
    it 'calls Stripe::Checkout::Session#create stripe invoicing enabled' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:invoice_creation]).to match({ 
          enabled: true,
          invoice_data: {
            description: an_instance_of(String),
            metadata: hash_including(
              account_id: account.id,
              billing_reason: "yunoo_checkout_session",
              products: anything,  # Now this will work
              user_id: user.id,
              user_locale: I18n.locale
            )
          }
        })
      end
      subject
    end
  end
end
