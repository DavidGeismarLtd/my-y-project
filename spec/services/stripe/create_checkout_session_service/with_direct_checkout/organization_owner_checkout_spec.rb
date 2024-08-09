require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:acquisition_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  let(:organization) { create(:organization, account:) }
  let(:user_type) { :organization_owner }
  context 'one time payment' do
    it 'calls Stripe::Checkout::Session#create with adjustable quantity' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:line_items]).to eq([{
                                          price: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
                                          quantity: 1,
                                          adjustable_quantity: { enabled: true }
                                        }])
      end
      subject
    end
  end
end
