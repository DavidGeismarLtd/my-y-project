module Cart
  extend ActiveSupport::Concern

  def cart
    session[:cart] ||= []
    session[:cart].map(&:symbolize_keys)
  end

  def empty_cart
    session[:cart] = []
  end

  def cart_items
    @cart_items = cart.map(&method(:build_cart_item))
  end

  def cart_includes_product(product_id)
    cart.pluck(:product_id).include?(product_id)
  end
end
