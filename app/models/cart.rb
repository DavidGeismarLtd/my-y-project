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
    return 0 if cart_items.empty?

    # Determine the target currency based on the first item's actual display currency
    first_item = cart_items.first
    first_price_result = FetchDisplayPriceService.call(first_item.product, first_item.currency)
    target_currency = first_price_result[:currency_code]

    @total ||= cart_items.reduce(0) do |total, item|
      # Use the same currency for all items to ensure consistent calculation
      price_result = FetchDisplayPriceService.call(item.product, target_currency)
      total + (price_result[:price_cents] * item.quantity.to_i)
    end
  end

  def total_without_tax
    total_without_tax_cents.to_f / 100.0
  end

  def items_for_gtm
    return [] if cart_items.empty?

    # Use the same currency as the cart display currency for consistency
    target_currency = display_currency || account.default_currency_code

    @items_for_gtm ||= cart_items.map do |item|
      price_result = FetchDisplayPriceService.call(item.product, target_currency)
      {
        item_id: item.product.id,
        item_name: item.product.yunoo_title,
        currency: price_result[:currency_code],
        price: price_result[:price_cents],
        quantity: 1
      }
    end
  end

  def includes_product(product_id)
    cart_items.map(&:product_id).include?(product_id)
  end

  def display_currency
    # Return the currency of the first item after FetchDisplayPriceService fallback logic
    return account.default_currency_code if cart_items.empty?

    first_item = cart_items.first
    price_result = FetchDisplayPriceService.call(first_item.product, first_item.currency)
    price_result[:currency_code]
  end
end
