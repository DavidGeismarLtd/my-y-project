class CartItem
  include ActiveModel::Model
  attr_accessor :product_id, :learning_item_global_id, :quantity

  validate :learning_item_relates_to_product

  def product
    @product ||= Product.find(product_id)
  end

  def product_learning_item
    @product_learning_item ||= product.learning_item
  end

  def serialize
    {
      product_id: product_id,
      learning_item_global_id: learning_item_global_id,
      quantity: quantity
    }
  end

  def serialize_with_total
    {
      product_id: product_id,
      learning_item_global_id: learning_item_global_id,
      quantity: quantity,
      total_cents: total_cents
    }
  end

  def total_cents
    product.price_cents.to_i * quantity.to_i
  end

  def total
    total_cents.to_f / 100.O
  end

  def quantity
    @quantity || 1
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(item[:learning_item_global_id])
  end

  def learning_item_relates_to_product
    return if product_learning_item == learning_item

    return if product_learning_item.is_a?(Program) && learning_item.program == product_learning_item

    errors.add(:base, :invalid_learning_item_for_product, "#{product.yunoo_title} is invalid, try again later")
  end
end
