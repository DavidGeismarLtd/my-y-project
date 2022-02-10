class CheckoutService
  def initialize(continue_as_guest:, customer:, checkout_type:, shop:, session:)
    @continue_as_guest = continue_as_guest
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
    raise Stripe::APIError
    StripeSessionsCreator.new(
      user: @customer,
      account: @customer.account,
      cart: @session["#{@checkout_type}_#{@account.id}"].map(&:symbolize_keys),
      shop: @shop,
      checkout_type: @checkout_type
    ).perform
  end

  private

  def sign_up_step?
    (@customer.nil? || @customer.guest?) && !@continue_as_guest
  end
end
