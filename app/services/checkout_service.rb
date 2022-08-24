class CheckoutService
  attr_accessor(
    :user,
    :checkout_type,
    :shop,
    :session,
    :account
  )

  def initialize(user:, checkout_type:, shop:, session:)
    self.user = user
    self.checkout_type = checkout_type
    self.shop = shop
    self.account = shop.account
    self.session = session
  end

  def current_step
    return :sign_up if sign_up_step?

    :ready_to_checkout
  end

  def stripe_session
    Stripe::CreateCheckoutSessionService.call(
      user: user,
      cart: session["#{checkout_type}_#{account.id}"].map(&:symbolize_keys),
      checkout_type: checkout_type,
      stripe_payment_mode: stripe_payment_mode
    ).perform
  end

  private

  def stripe_payment_mode
    Stripe::PaymentModeService.call(
      cart_products
    )
  end

  def cart_products
    Product.find(
      current_cart.pluck(:product_id)
    )
  end

  def current_cart
    @current_cart ||= session["#{checkout_type}_#{account.id}"].map(&:symbolize_keys)
  end

  def sign_up_step?
    user.nil?
  end
end
