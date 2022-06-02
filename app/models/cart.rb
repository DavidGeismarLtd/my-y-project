class Cart
  include ActiveModel::Model
  attr_accessor :cart_items, :cart_items_attributes

  def initialize(session, tenant_id)
    @session = session
    @tenant_id = tenant_id
  end

  def build
    @cart_items = session_cart.map do |cart_item_content|
      CartItem.new(
        cart_item_content
      )
    end
    self
  end

  def session_cart
    @session["cart_#{@tenant_id}"] || []
  end

  def cart_items
    @cart_items || []
  end

  def cart_items_attributes=(attributes)
    @cart_items ||= []
    attributes.each do |_i, cart_item_params|
      @cart_items.push(CartItem.new(cart_item_params))
    end
  end

  def total
    @total ||= cart_items.reduce(0) do |total, item|
      total.to_f + item.product.price_cents.to_f
    end / 100.to_f
  end

  def items_for_gtm
    @items_for_gtm ||= cart_items.map do |item|
      {
        item_id: item.product.id,
        item_name: item.product.yunoo_title,
        currency: item.product.account.shop.currency,
        price: item.product.price_cents,
        quantity: 1
      }
    end
  end

  def includes_product(product_id)
    cart_items.map(&:product_id).include?(product_id)
  end

  def delete(product_id); end

  def to_session
    cart_items.map(&:to_session)
  end

  def update(cart_items_params)
    self.cart_items = cart_items_params.map do |cart_item_params|
      CartItem.new(cart_item_params)
    end
    @session["cart_#{@tenant_id}"] = to_session
    self
  end
end
