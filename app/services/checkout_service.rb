class CheckoutService
  attr_accessor(
    :user,
    :checkout_type,
    :session,
    :account
  )

  def initialize(user:, account:, checkout_type:, session:)
    self.user = user
    self.checkout_type = checkout_type
    self.account = account
    self.session = session
    # log session details for debugging
    Rails.logger.info "Initializing CheckoutService for user: #{user&.email}, checkout_type: #{checkout_type}, session: #{session.inspect}"
  end

  def current_step
    return :sign_up if sign_up_step?

    return :select_quantity if select_quantity_step?

    :ready_to_checkout
  end

  def stripe_session
    # log session details for debugging
    Rails.logger.info "Creating Stripe session for user: #{user&.email}, account: #{account.id}, checkout_type: #{session["#{checkout_type}_#{account.id}"]}, session: #{session.inspect}"
    Stripe::CreateCheckoutSessionService.call(
      user:,
      cart: session["#{checkout_type}_#{account.id}"].map(&:symbolize_keys),
      checkout_type:,
      currency: session["tenant_#{account.id}_currency"],
      payment_mode:
    )
  end

  private

  def select_quantity_step?
    user.organization_owner? && [:direct_buy, "direct"].include?(checkout_type) && checkout_type&& session["#{checkout_type}_#{account.id}"].first&.try(:[], :quantity).nil?
  end

  def payment_mode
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
