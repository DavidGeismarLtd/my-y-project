class CartCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!

  def create
    prevent_administrator_checkout

    checkout = CheckoutService.new(
      customer: current_user,
      checkout_type: :cart,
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

  private

  def prevent_administrator_checkout
    if current_administrator
      flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
      program = Product.find(
        add_to_cart_params.first[:product_id]
      ).item
      redirect_to cart_path and return
    end
  end
end
