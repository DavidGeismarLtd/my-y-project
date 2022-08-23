require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'

  let(:checkout_type) { 'cart' }
  let(:program) do
    create(
      :program,
      :with_future_start_date_sessions,
      :unique,
      account: account
    )
  end
  let(:learning_item) do
    program.open_for_registrations_session
  end
  let(:product) do
    create(
      :product,
      account: account,
      stripe_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
      learning_item: program
    )
  end
  let(:cart) do
    [
      {
        learning_item_global_id: learning_item.to_global_id,
        product_id: product.id
      }
    ]
  end
  context 'general' do
    it 'calls Stripe::Checkout::Session#create with the correct line items' do
      expect(Stripe::Checkout::Session).to receive(:create).with(hash_including(
                                                                   line_items: [{
                                                                     price: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
                                                                     quantity: 1
                                                                   }]
                                                                 ))
      subject
    end

    it 'allow_promotion_codes' do
      expect(Stripe::Checkout::Session).to receive(:create).with(
        a_hash_including(
          allow_promotion_codes: true
        )
      )
      subject
    end

    it 'collects tax_id' do
      expect(Stripe::Checkout::Session).to receive(:create).with(
        a_hash_including(
          tax_id_collection: {
            enabled: true
          }
        )
      )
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
