# booking system
#
class DirectCheckoutsController < ApplicationController
  include CheckoutSupport
  rescue_from Learning360::ApiResponseError, with: :handle_360_api_error

  def create
    authorize :checkout, :create?
    case checkout.current_step
    when :sign_up
      store_current_location_and_redirect
    when :ready_to_checkout
      # checks if the session is full
      if current_learning_item.is_a?(Session) && !session_checkout_has_available_seats
        return handle_full_session_error_redirect
      end

      return subscribe_user_to_free_product_and_redirect_to_thank_you_page if current_product.stripe_checkout_mode_free?

      update_session_and_redirect_to_stripe_checkout
    end
  end

  private

  def update_session_and_redirect_to_stripe_checkout
    session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
    redirect_to_stripe_checkout
  end

  def store_current_location_and_redirect
    return redirect_to_select_account_type if current_tenant.has_enterprise_features

    redirect_to_sign_up
  end

  def redirect_to_select_account_type
    redirect_to select_account_path(
      redirect_after_sign_in: redirect_after_sign_in_url
    )
  end

  def redirect_after_sign_in_url
    uri = URI.parse(request.original_url)
    new_query_ar = URI.decode_www_form(String(uri.query)) << %w[checkout_type direct]
    new_query_ar << ['checkout', checkout_params.first.to_query]
    uri.query = URI.encode_www_form(new_query_ar)
    uri.to_s
  end

  def redirect_to_sign_up
    redirect_to new_user_registration_path(
      checkout_type: 'direct',
      checkout: checkout_params.first
    )
  end

  def subscribe_user_to_free_product_and_redirect_to_thank_you_page
    subscribe_user_to_free_product
    redirect_to thank_you_path(free_product_id: current_product.id)
  end

  def handle_full_session_error_redirect
    flash[:error] = I18n.t('checkout.errors.full_session', session_details: current_learning_item.yunoo_title)
    redirect_to on_error_path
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

  def products_learning_items
    [{
      product_id: current_product_id,
      learning_item_global_id: current_learning_item_id
    }]
  end

  def subscribe_user_to_free_product
    IndividualLearners::CreateAndRegisterCustomerToLearningItemsService.call(
      customer: current_user,
      locale: I18n.locale,
      products_learning_items: products_learning_items,
      payment_transaction: nil
    )
  end

  def handle_360_api_error
    flash[:error] = 'An error happened'
    redirect_to on_error_path
  end

  def checkout_params
    return [] unless params[:checkout].present?

    [params[:checkout].permit(%i[product_id learning_item_global_id quantity]).to_h.symbolize_keys]
  end
end
