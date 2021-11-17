module Cart
  extend ActiveSupport::Concern

  def cart
    session["cart_#{current_tenant.id}"] ||= []
    session["cart_#{current_tenant.id}"].map(&:symbolize_keys)
  end

  def empty_cart
    session["cart_#{current_tenant.id}"] = []
  end

  def cart_items
    @cart_items = cart.map(&method(:build_cart_item))
  end

  def cart_includes_product(product_id)
    cart.pluck(:product_id).include?(product_id)
  end
end
