class Checkout
  # This model has no database on its own
  # It declaratively orchestrate the checkout step by step
  # It ensures conditions are fulfilled at each step
  attr_accessor :cart

  def initialize(cart:)
    @cart = cart
  end
end
