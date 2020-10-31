module Cart
  extend ActiveSupport::Concern

  def cart
    session[:cart].map(&:symbolize_keys)
  end

  def cart=(items)
    empty_cart
    session[:cart] = items
  end

  def empty_cart
    session[:cart] = []
  end

  # Not used for now but to add some day when we want to handle multiple products in cart

  # def add_to_cart(items)
  #   temp_cart = cart
  #   self.cart = temp_cart + items
  # end
end
