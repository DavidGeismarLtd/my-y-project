class CartCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!

  def create
    # prevent admin checkout
    if current_administrator
      flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
      redirect_to cart_path and return
    end

    checkout = CheckoutService.new(
      customer: current_user,
      checkout_type: :cart,
      shop: current_shop,
      session: session
    )
    case checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path and return
    when :ready_to_checkout
      @stripe_session = checkout.stripe_session
    end

    render 'checkouts/checkout'
  end
end
