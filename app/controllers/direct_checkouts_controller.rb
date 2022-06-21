# booking system
#
class DirectCheckoutsController < ApplicationController
  include CheckoutSupport
  rescue_from Learning360::ApiResponseError, with: :handle_360_api_error, only: :create

  def create
    authorize :checkout, :create?

    case checkout.current_step
    when :sign_up
      store_user_location!(checkout: checkout_params.first)
      redirect_to new_user_registration_path(checkout_type: 'direct', checkout: checkout_params.first) and return
    when :ready_to_checkout
      # checks if the session is full
      run_session_checks if current_learning_item.is_a?(Session)
      if current_product.stripe_checkout_mode_free?
        handle_free_product
        redirect_to thank_you_path(free_product_id: current_product.id) and return
      end
      session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
      redirect_to_stripe_checkout
    end
  end

  private

  def run_session_checks
    return if session_checkout_has_available_seats

    flash[:error] = I18n.t('checkout.errors.full_session', session_details: current_learning_item.yunoo_title)
    redirect_to on_error_path and return
  end

  def session_checkout_has_available_seats
    SessionHasAvailableSeatsService.call(
      learning_item_global_id: current_learning_item_id
    )
  end

  def current_product
    @current_product ||= Product.find_by(id: current_product_id)
  end

  def current_product_id
    @current_product_id ||= checkout_params.first[:product_id]
  end

  def current_learning_item
    @current_learning_item ||= GlobalID::Locator.locate(current_learning_item_id)
  end

  def current_learning_item_id
    @current_learning_item_id ||= checkout_params.first[:learning_item_global_id]
  end

  def products
    [{
      product_id: current_product_id,
      learning_item_global_id: current_learning_item_id
    }]
  end

  def handle_free_product
    LmsRegistrationService.call(
      user_id: current_user.id,
      locale: I18n.locale,
      products: products,
      payment_transaction_id: nil
    )
  end

  def handle_360_api_error
    flash[:error] = 'An error happened'
    redirect_to on_error_path
  end

  def checkout_params
    return [] unless params[:checkout].present?

    [params[:checkout].permit(%i[product_id learning_item_global_id]).to_h.symbolize_keys]
  end
end
