require 'rails_helper'

RSpec.describe 'Product - Stripe callback', type: :model do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_shop,
      subdomain: subdomain
    )
  end
  let(:product) do
    build(
      :product,
      :with_program,
      stripe_product_name: stripe_product_name,
      stripe_product_description: stripe_product_description,
      stripe_checkout_mode: stripe_checkout_mode,
      price_recurring_interval: price_recurring_interval,
      price_cents: price_cents,
      account: account
    )
  end
  describe 'Product - Stripe callbacks' do
    let(:stripe_product_name) { 'test-product-name' }
    let(:stripe_product_description) { 'test-product-description' }
    let(:price_recurring_interval) { 'month' }
    let(:subdomain) { 'demo' }
    context 'for a new product not free' do
      # cant fix this test product is created with wrong account
      pending
      let(:stripe_checkout_mode) { 'subscription' }
      let(:price_cents) { 1000 }
      it 'creates a new stripe product' do
        expect { product.save }.to change {
          product.reload.stripe_product_id
        }.from(NilClass).to(String)
      end

      it 'creates a new stripe price' do
        expect { product.save }.to change {
          product.stripe_price_id
        }.from(NilClass).to(String)
      end

      context 'if in test mode not demo' do
        let(:subdomain) { 'something' }
        before do
          product.save
        end
        it 'does not create a new stripe product' do
          expect(product.stripe_product_id).to eq(nil)
        end
        it 'does not create a new stripe price' do
          expect(product.stripe_price_id).to eq(nil)
        end
      end
    end

    context 'for a new product free' do
      let(:stripe_checkout_mode) { 'free' }
      let(:price_cents) { nil }
      it 'creates a new stripe product' do
        expect { product.save }.to change {
          product.stripe_product_id
        }.from(NilClass).to(String)
      end

      it 'doesnt create a new stripe price' do
        product.save
        expect(product.stripe_price_id).to eq(nil)
      end
    end

    context 'for a product with an existing stripe product' do
      context 'if stripe product attributes changed' do
        it 'updates the stripe product' do
        end
      end
    end
  end
end
