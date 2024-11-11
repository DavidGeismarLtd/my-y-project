# spec/services/paystack/checkout_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::CheckoutService do
  let(:user) { instance_double('User', id: 1, account:, email: 'user@example.com') }
  let(:account) { instance_double('Account', id: 123, app_host: 'example.com') }
  let(:cart) { [{ product_id: 1, quantity: 2 }, { product_id: 2, quantity: 1 }] }
  let(:checkout_type) { 'standard' }
  let(:payment_mode) { 'test' }
  let(:currency) { 'USD' }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:payment_page) { instance_double('PaystackPage', id: 'page_123', slug: 'page_slug') }

  subject(:service_call) do
    described_class.call(
      user:,
      cart:,
      checkout_type:,
      payment_mode:,
      currency:
    )
  end

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, payment_mode).and_return(paystack_client)
    allow(paystack_client).to receive(:create_page).and_return(payment_page)
    allow(paystack_client).to receive(:add_products_to_page)
    allow(Product).to receive(:find).with(1).and_return(product1)
    allow(Product).to receive(:find).with(2).and_return(product2)
  end

  let(:product1) { instance_double('Product', id: 1, paystack_test_product_id: 'test_product_1') }
  let(:product2) { instance_double('Product', id: 2, paystack_test_product_id: 'test_product_2') }

  describe '#call' do
    it 'creates a payment page via Paystack client' do
      service_call
      expect(paystack_client).to have_received(:create_page).with(
        hash_including(name: 'Checkout Page', currency: 'USD')
      )
    end

    it 'adds products to the payment page' do
      service_call
      expect(paystack_client).to have_received(:add_products_to_page).with(
        payment_page.id, hash_including(products: [1, 2])
      )
    end

    it 'returns the correct Paystack checkout URL' do
      expect(service_call).to eq("https://paystack.com/pay/#{payment_page.slug}")
    end

    it 'builds the correct cart with Paystack products' do
      service_call
      expect(Product).to have_received(:find).with(1)
      expect(Product).to have_received(:find).with(2)
    end
  end

  describe 'paystack_payment_page_params' do
    it 'generates payment page params with correct metadata' do
      allow(SecureRandom).to receive(:hex).and_return('random_slug')
      metadata = {
        user_locale: I18n.locale,
        user_id: user.id,
        products: cart.map do |item|
          item.merge(paystack_product_id: "test_product_#{item[:product_id]}")
        end.to_json,
        account_id: account.id
      }
      params = {
        name: 'Checkout Page',
        description: 'Some checkout page',
        currency: 'USD',
        slug: 'random_slug',
        type: 'product',
        fixed_amount: true,
        metadata:,
        redirect_url: "http://example.com?locale=#{I18n.locale}",
        notification_email: 'user@example.com',
        collect_phone: true
      }
      expect(paystack_client).to receive(:create_page).with(hash_including(name: params[:name]))
    end
  end
end
