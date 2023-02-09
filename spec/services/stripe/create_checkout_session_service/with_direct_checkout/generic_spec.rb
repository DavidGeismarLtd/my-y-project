require_relative '../shared_context'
RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'
  let(:checkout_type) { 'direct' }
  let(:stripe_checkout_mode) { 'payment' }
  let(:price_recurring_interval) { nil }

  it 'calls Stripe::Checkout::Session#create with the correct line items' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:line_items]).to eq([{
                                        price: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
                                        quantity: 1
                                      }])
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
      expect(args[:tax_id_collection]).to eq({ enabled: true })
    end
    subject
  end

  it 'has automatic tax enables' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:automatic_tax]).to eq({ enabled: true })
    end
    subject
  end

  it 'has a success and a cancel url' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:success_url]).to eq('http://subdomain.lvh.me/fr/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}')
      expect(args[:cancel_url]).to eq('http://subdomain.lvh.me/fr/products/formation-1')
    end
    subject
  end

  it 'has the correct metadata' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:metadata]).to eq({
                                      user_locale: :fr,
                                      shop_id: shop.id,
                                      user_id: customer.id,
                                      products: cart.to_json,
                                      account_id: account.id
                                    })
    end
    subject
  end

  it 'collects the billing address' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:billing_address_collection]).to eq('required')
    end
    subject
  end

  it 'doesnt allow stripe invoicing' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:invoice_creation]).to eq({ enabled: false })
    end
    subject
  end

  it 'allows card and sepa debit' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:payment_method_types]).to eq(%w[card])
    end
    subject
  end

  it 'calls Stripe::Checkout::Session#create with the correct payment_params' do
    expect(Stripe::Checkout::Session).to receive(:create) do |args|
      expect(args[:submit_type]).to eq('pay')
      expect(args[:payment_intent_data]).to eq({
                                                 application_fee_amount: 750
                                               })
    end
    subject
  end
end
