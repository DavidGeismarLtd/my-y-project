class CartItem
  include ActiveModel::Model
  attr_accessor :product_id, :learning_item_global_id, :quantity

  # def id
  #   product_id
  # end

  def product
    @product ||= Product.find(product_id)
  end

  def to_session
    {
      product_id: product_id,
      learning_item_global_id: learning_item_global_id,
      quantity: quantity
    }
  end

  def quantity
    @quantity || 1
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(item[:learning_item_global_id])
  end
end
