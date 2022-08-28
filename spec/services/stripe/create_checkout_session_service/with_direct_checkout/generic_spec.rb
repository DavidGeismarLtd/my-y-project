require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'

  it 'calls Stripe::Checkout::Session#create with the correct line items' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      line_items: stripe_line_items
    )
    subject
  end

  it 'allow_promotion_codes' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      allow_promotion_codes: true
    )
    subject
  end

  it 'collects tax_id' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      tax_id_collection: {
        enabled: true
      }
    )
    subject
  end

  it 'has automatic tax enables' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      automatic_tax: {
        enabled: true
      }
    )
    subject
  end

  it 'has a success and a cancel url' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      success_url: success_url_with_default,
      cancel_url: cancel_url_with_default
    )
    subject
  end

  it 'has the correct metadata' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      user_locale: 'fr',
      shop_id: shop.id,
      user_id: user.id,
      products: cart.to_json,
      account_id: account.id
    )
    subject
  end

  it 'collects the billing address' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      billing_address_collection: 'required'
    )
    subject
  end

  it 'allows card and sepa debit' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      payment_method_types: %w[card sepa_debit],
    )
    subject
  end

  it 'calls Stripe::Checkout::Session#create with the correct payment_params' do
    expect(Stripe::Checkout::Session).to receive(:create).with(
      submit_type: 'pay',
      payment_intent_data: {
        application_fee_amount: 10
      }
    )
    subject
  end
end
