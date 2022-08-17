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
    StripeSessionsCreator.new(
      user: user,
      cart: session["#{checkout_type}_#{account.id}"].map(&:symbolize_keys),
      checkout_type: checkout_type
    ).perform
  end

  private

  def sign_up_step?
    user.nil?
  end
end
