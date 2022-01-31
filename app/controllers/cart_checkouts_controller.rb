class CartCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!

  def create
    authorize :checkout, :create?

    checkout = CheckoutService.new(
      continue_as_guest: params[:continue_as_guest],
      customer: current_or_guest_user,
      checkout_type: :cart,
      shop: current_shop,
      session: session
    )
    case checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path(checkout_type: 'cart') and return
    when :ready_to_checkout
      @stripe_session = checkout.stripe_session
    end

    render 'checkouts/checkout'
  end
end
