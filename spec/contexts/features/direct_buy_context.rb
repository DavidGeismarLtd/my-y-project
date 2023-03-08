require 'rails_helper'
RSpec.shared_context 'direct_buy_context', shared_context: :metadata do
  let(:stripe_price_id) { 'price_1M9QlxAR2BXLFdw0iCX3ubNU' }
  let(:stripe_product_id) { 'prod_MtDCZaKFGS4Erv' }
  let(:stripe_checkout_mode) { 'payment' }
  let(:price_recurring_interval) { 'month' }
  let(:product) do
    create(
      :product,
      :published,
      stripe_test_price_id: stripe_price_id,
      stripe_payment_mode: 'test',
      stripe_test_product_id: stripe_product_id,
      stripe_checkout_mode:,
      price_recurring_interval:,
      learning_item:,
      account:
    )
  end

  before do
    visit "http://subdomain.lvh.me/fr/products/#{product.slug}"
  end
end
