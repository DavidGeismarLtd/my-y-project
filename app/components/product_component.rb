# frozen_string_literal: true

# A card representing a product
class ProductComponent < ViewComponent::Base
  include ProductHelper

  attr_accessor(
    :product,
    :currency
  )

  def initialize(product:, currency: nil)
    self.product = product
    self.currency = currency
    super()
  end

  def datalayer_params
    {
      event: 'select_item',
      user_id: helpers.current_user&.id,
      ecommerce: {
        items: items_params
      }
    }
  end

  def formatted_price
    price_result = FetchDisplayPriceService.call(product, helpers.current_currency.code)
    helpers.format_price(product, price_result[:price_cents], price_result[:currency_code])
  end

  private

  def items_params
    [{
      item_id: product.id,
      item_name: product.yunoo_title,
      currency:,
      price:,
      quantity: 1
    }]
  end

  def price
    return product.default_price_without_tax_cents unless product.acquisition_mode_free?

    0
  end
end
