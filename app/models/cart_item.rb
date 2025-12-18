class CartItem
  include ActiveModel::Model
  attr_accessor :product_id, :learning_item_global_id, :quantity, :currency

  validate :learning_item_relates_to_product

  def product
    @product ||= Product.find(product_id)
  end

  def product_learning_item
    @product_learning_item ||= product.learning_item
  end

  def serialize
    {
      product_id:,
      learning_item_global_id:,
      quantity:,
      currency:
    }
  end

  def serialize_with_total_without_tax
    {
      product_id:,
      learning_item_global_id:,
      quantity:,
      unit_price:,
      total_without_tax_cents:,
      currency:,
      display_currency:
    }
  end

  # def total_cents
  #   FetchDisplayPriceService.call(product, ActsAsTenant.current_tenant.default_currency).cents * quantity.to_i
  # end

  def unit_price
    @unit_price ||= begin
      price_result = FetchDisplayPriceService.call(product, currency, quantity)
      price_result[:price_cents]
    end
  end

  def display_currency
    @display_currency ||= begin
      price_result = FetchDisplayPriceService.call(product, currency, quantity)
      price_result[:currency_code]
    end
  end

  def total_without_tax_cents
    unit_price * quantity.to_i
  end

  def quantity
    @quantity || 1
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(learning_item_global_id)
  end

  # TO DO check for this
  def learning_item_relates_to_product
    return if product_learning_item == learning_item

    return if product_learning_item.sessionable? && learning_item.sessionable == product_learning_item

    errors.add(:base, :invalid_learning_item_for_product, "#{product.yunoo_title} is invalid, try again later")
  end
end
