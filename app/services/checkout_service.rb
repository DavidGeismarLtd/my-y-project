class CheckoutService
  attr_accessor :customer, :checkout_type, :session

  def initialize(customer:, checkout_type:, shop:, session:)
    @customer = customer
    @checkout_type = checkout_type
    @shop = shop
    @account = shop.account
    @session = session
  end

  def current_step
    return :sign_up if customer.nil?

    :ready_to_checkout
  end

  def stripe_session
    StripeSessionsCreator.new(
      @customer,
      @session["#{@checkout_type}_#{@account.id}"].map(&:symbolize_keys),
      @shop,
      @checkout_type
    ).perform
  end
end
