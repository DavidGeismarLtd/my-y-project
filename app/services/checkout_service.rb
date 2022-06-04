class CheckoutService
  def initialize(customer:, checkout_type:, shop:, session:)
    @customer = customer
    @checkout_type = checkout_type
    @shop = shop
    @account = shop.account
    @session = session
  end

  def current_step
    return :sign_up if sign_up_step?

    :ready_to_checkout
  end

  def stripe_session
    StripeSessionsCreator.new(
      user: @customer,
      cart: @session["#{@checkout_type}_#{@account.id}"].map(&:symbolize_keys),
      checkout_type: @checkout_type
    ).perform
  end

  private

  def sign_up_step?
    @customer.nil?
  end
end
