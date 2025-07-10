class Cart
  include ActiveModel::Model
  attr_accessor :currency
  attr_writer :cart_items

  def cart_items
    @cart_items || []
  end

  def cart_items_attributes=(attributes = [])
    @cart_items ||= []

    return if attributes.nil?

    if attributes.is_a?(Array)
      attributes.each do |cart_item_params|
        @cart_items.push(CartItem.new(cart_item_params))
      end
    else
      attributes.each do |_i, cart_item_params|
        @cart_items.push(CartItem.new(cart_item_params))
      end
    end
  end

  def serialize
    cart_items.map(&:serialize)
  end

  def serialize_with_total_without_tax
    {
      cart: cart_items.map(&:serialize_with_total_without_tax),
      total_without_tax_cents:,
      currency:
    }
  end

  def total_without_tax_cents
    @total ||= cart_items.reduce(0) do |total, item|
      total + (
        FetchDisplayPriceService.call(item.product, item.currency) * item.quantity.to_i
      )
    end
  end

  def total_without_tax
    total_without_tax_cents.to_f / 100.0
  end

  def items_for_gtm
    @items_for_gtm ||= cart_items.map do |item|
      {
        item_id: item.product.id,
        item_name: item.product.yunoo_title,
        currency:,
        price: FetchDisplayPriceService.call(item.product, item.currency),
        quantity: 1
      }
    end
  end

  def includes_product(product_id)
    cart_items.map(&:product_id).include?(product_id)
  end
end
