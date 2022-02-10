class CartCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?
    case @checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path(checkout_type: 'cart') and return
    when :ready_to_checkout
      begin
        @stripe_session = @checkout.stripe_session
      rescue Stripe::APIError => e
        Sentry.capture_exception(e)
        flash[:error] = I18n.t('checkout.errors.stripe')
        redirect_to on_error_path and return
      end
    end

    render 'checkouts/checkout'
  end
end
