class CartCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?
    case checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path(
        I18n.locale,
        checkout_type: 'cart'
      )
    when :ready_to_checkout
      redirect_to_stripe_checkout
    end
  end
end
