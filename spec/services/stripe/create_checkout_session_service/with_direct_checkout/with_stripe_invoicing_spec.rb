require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:acquisition_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  let(:invoicing_service) { 'stripe' }
  context 'with stripe invoicing' do
    it 'calls Stripe::Checkout::Session#create stripe invoicing enabled' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:invoice_creation]).to match({ 
          enabled: true,
          invoice_data: {
            metadata: hash_including(
              account_id: account.id,
              billing_reason: "yunoo_checkout_session",
              products: instance_of(String),
              shop_id: shop.id,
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
