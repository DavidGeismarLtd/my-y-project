# frozen_string_literal: true

# A card representing a product
class ProductComponent < ViewComponent::Base
  attr_accessor(
    :product,
    :currency
  )

  def initialize(product:, currency: nil)
    self.product = product.decorate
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
    }.to_json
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
    return product.price_without_tax_cents unless product.stripe_checkout_mode_free?

    0
  end
end
