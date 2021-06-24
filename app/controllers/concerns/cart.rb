module Cart
  extend ActiveSupport::Concern

  def cart
    current_cart ||= []
    current_cart.map(&:symbolize_keys)
  end

  def cart=(items)
    empty_cart
    session[:cart] = items
  end

  def empty_cart
    session[:cart] = []
  end

  def cart_items
    @cart_items = cart.map(&method(:build_cart_item))
  end

  def build_cart_item(item)
    {
      product: Product.find(item[:product_id]),
      session: Session.find(item[:session_id])
    }
  end
end
