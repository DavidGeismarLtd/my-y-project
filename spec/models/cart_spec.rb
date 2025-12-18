require 'rails_helper'

RSpec.describe Cart, type: :model do
  let(:cart) { Cart.new }
  let(:account) { create(:account, :with_default_currency_usd, :with_currency_eur, :with_default_language_fr) }
  let(:product_1) { create(:product, account:) }
  let(:product_2) { create(:product, account:) }

  describe '#cart_items_attributes=' do
    it 'creates cart items from attributes' do
      attributes = [
        { product_id: 1, quantity: 2 },
        { product_id: 2, quantity: 3 }
      ]

      cart.cart_items_attributes = attributes

      expect(cart.cart_items.length).to eq(2)
      expect(cart.cart_items[0]).to be_an_instance_of(CartItem)
      expect(cart.cart_items[1]).to be_an_instance_of(CartItem)
    end
  end

  describe '#serialize' do
    it 'returns serialized cart items' do
      cart_item = CartItem.new(product_id: 1, quantity: 2)
      cart.cart_items = [cart_item]

      serialized_items = cart.serialize

      expect(serialized_items.length).to eq(1)
      expect(serialized_items[0]).to eq(cart_item.serialize)
    end
  end

  describe '#serialize_with_total_without_tax' do
    it 'returns serialized cart items with total without tax' do
      cart_item = CartItem.new(product_id: product_1.id, quantity: 2, currency: 'USD')
      cart.cart_items = [cart_item]
      cart.currency = 'USD'

      serialized_cart = cart.serialize_with_total_without_tax

      expect(serialized_cart[:cart].length).to eq(1)
      expect(serialized_cart[:cart][0]).to eq(cart_item.serialize_with_total_without_tax)
      expect(serialized_cart[:total_without_tax_cents]).to eq(cart.total_without_tax_cents)
      expect(serialized_cart[:currency]).to eq(cart.currency)
    end
  end

  describe '#total_without_tax_cents' do
    it 'calculates the total without tax in cents' do
      cart_item1 = CartItem.new(product_id: product_1.id, quantity: 2, currency: 'USD')
      cart_item2 = CartItem.new(product_id: product_2.id, quantity: 3, currency: 'USD')
      cart.cart_items = [cart_item1, cart_item2]

      allow(FetchDisplayPriceService).to receive(:call).and_return({ price_cents: 500, currency_code: 'USD' })

      expect(cart.total_without_tax_cents).to eq(2500)
    end
  end

  describe '#total_without_tax' do
    it 'calculates the total without tax' do
      cart_item = CartItem.new(product_id: product_1.id, quantity: 2, currency: 'USD')
      cart.cart_items = [cart_item]

      allow(FetchDisplayPriceService).to receive(:call).and_return({ price_cents: 500, currency_code: 'USD' })

      expect(cart.total_without_tax).to eq(10.0)
    end
  end

  describe '#items_for_gtm' do
    it 'returns items for Google Tag Manager' do
      product = create(:product, account:, yunoo_title: 'Test Product')
      cart_item = CartItem.new(product_id: product.id)
      cart.cart_items = [cart_item]

      allow(FetchDisplayPriceService).to receive(:call).and_return({ price_cents: 500, currency_code: 'USD' })

      items_for_gtm = cart.items_for_gtm

      expect(items_for_gtm.length).to eq(1)
      expect(items_for_gtm[0][:item_id]).to eq(product.id)
      expect(items_for_gtm[0][:item_name]).to eq(product.yunoo_title)
      expect(items_for_gtm[0][:currency]).to eq('USD')  # Should match the service response
      expect(items_for_gtm[0][:price]).to eq(500)
      expect(items_for_gtm[0][:quantity]).to eq(1)
    end
  end

  describe '#includes_product' do
    it 'returns true if cart includes the product' do
      product_id = 1
      cart_item = CartItem.new(product_id:)
      cart.cart_items = [cart_item]

      expect(cart.includes_product(product_id)).to be true
    end

    it 'returns false if cart does not include the product' do
      product_id = 1
      cart_item = CartItem.new(product_id: 2)
      cart.cart_items = [cart_item]

      expect(cart.includes_product(product_id)).to be false
    end
  end
end
