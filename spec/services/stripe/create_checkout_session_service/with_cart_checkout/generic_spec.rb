require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'

  let(:stripe_checkout_mode) { 'payment' }
  let(:checkout_type) { 'cart' }
  let(:price_recurring_interval) { nil }

  let(:learning_item) do
    product.next_open_for_registrations_session
  end

  # let(:cart) do
  #   [
  #     {
  #       learning_item_global_id: learning_item.to_global_id,
  #       product_id: product.id
  #     }
  #   ]
  # end

  context 'general' do
    it 'calls Stripe::Checkout::Session#create with the correct line items' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:line_items]).to eq(
          [{
            price: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
            quantity: 1,
            adjustable_quantity: { enabled: false }
          }]
        )
      end
      subject
    end

    it 'allow_promotion_codes' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:allow_promotion_codes]).to eq(true)
      end
      subject
    end

    it 'collects tax_id' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:tax_id_collection]).to eq(
          { enabled: true }
        )
      end
      subject
    end

    # it 'has automatic tax enables' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     automatic_tax: {
    #       enabled: true
    #     },
    #     anything
    #   )
    #   subject
    # end

    # it 'has a success and a cancel url' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     success_url: "http://test.lvh.me:3000/fr/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}",
    #     cancel_url: "http://test.lvh.me:3000/fr/cart",
    #     anything
    #   )
    #   subject
    # end

    # it 'has the correct metadata' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     user_locale: 'fr',
    #     shop_id: shop.id,
    #     user_id: user.id,
    #     products: cart.to_json,
    #     account_id: account.id,
    #     anything
    #   )
    #   subject
    # end
    #
    # it 'collects the billing address' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     billing_address_collection: 'required',
    #     anything
    #   )
    #   subject
    # end
    #
    # it 'allows card and sepa debit' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     payment_method_types: %w[card sepa_debit],
    #     anything
    #   )
    #   subject
    # end
    #
    # it 'calls Stripe::Checkout::Session#create with the correct payment_params' do
    #   expect(Stripe::Checkout::Session).to receive(:create).with(
    #     submit_type: 'pay',
    #     payment_intent_data: {
    #       application_fee_amount: 10
    #     },
    #     anything
    #   )
    #   subject
    # end
  end
end
