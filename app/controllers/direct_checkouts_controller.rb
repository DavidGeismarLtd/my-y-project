class DirectCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?

    case @checkout.current_step
    when :sign_up
      store_user_location!(checkout: checkout_params.first)
      redirect_to new_user_registration_path(checkout_type: 'direct', checkout: checkout_params.first) and return
    when :ready_to_checkout
      session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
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

  private

  def checkout_params
    return [] unless params[:checkout].present?

    [params[:checkout].permit(%i[product_id session_id]).to_h.symbolize_keys]
  end
end
