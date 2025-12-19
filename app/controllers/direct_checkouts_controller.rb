# booking system
#
class DirectCheckoutsController < ApplicationController
  skip_before_action :reset_direct_checkout_session
  skip_before_action :authenticate_user!
  include CheckoutSupport
  include IdentifyUserPathSupport
  rescue_from Learning360::ApiResponseError, with: :handle_360_api_error

  def create
    authorize :checkout, :create?
    session["#{checkout_type}_#{current_tenant.id}"] = checkout_params.to_a
    # log session details for debugging
    Rails.logger.info "Creating CheckoutService for user: #{current_user&.email}, checkout_type: #{checkout_type}, session: #{session["direct_buy_#{current_tenant.id}"].inspect}"
    case checkout.current_step
    when :sign_up
      # force storing location for after_sign_in_pat cause here request can be post (checkout with session)
      store_user_location!(checkout: checkout_params.first)
      redirect_to identify_user_path
    when :select_quantity
      redirect_to select_quantity_path(product_id: current_product.id)
    when :ready_to_checkout
      # checks if the session is full
      return handle_full_session_error_redirect if is_fully_bookable_item? && !session_checkout_has_available_seats

      # checks if user already registered and automatically redirects him to lms if it s the case
      if current_user&.customer? && user_has_access_to_learning_item?
        flash[:notice] = I18n.t('direct_checkouts.already_subscribed.message')
        return redirect_to product_path(current_product)
      end

      return subscribe_user_to_free_product_and_redirect_to_thank_you_page if current_product.acquisition_mode_free?

      update_session_and_redirect_to_payment_processor_checkout
    end
  end

  def select_quantity
    @product = Product.find(params[:product_id])
    price_result = FetchDisplayPriceService.call(@product, helpers.current_currency.code)
    @local_price = price_result[:price_cents]
    @display_currency = price_result[:currency_code]
  end

  private

  def is_fully_bookable_item?
    current_learning_item.is_a?(ThreeSixtyLearning::Session) ||
      current_learning_item.is_a?(RiseUp::SessionGroup)
  end

  def update_session_and_redirect_to_payment_processor_checkout
    session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
    # log checkout_params for debugging
    Rails.logger.info "Checkout params for user: #{current_user&.email}, checkout_type: #{checkout_type}, params: #{checkout_params.inspect}"
    # log session details for debugging
    Rails.logger.info "Updating session for user: #{current_user&.email}, checkout_type: #{checkout_type}, session: #{session["direct_buy_#{current_tenant.id}"].inspect}"
    redirect_to_payment_processor_checkout
  end

  def checkout_type
    'direct'
  end

  def checkout_mode
    current_product.acquisition_mode
  end

  def checkout_mode
    current_product.acquisition_mode
  end

  def subscribe_user_to_free_product_and_redirect_to_thank_you_page
    subscribe_user_to_free_product
    redirect_to thank_you_path(free_product_id: current_product.id)
  end

  def user_has_access_to_learning_item?
    Registration.find_by(
      user: current_user,
      learning_item: current_learning_item,
      access_status: 'granted'
    )
  end

  def handle_full_session_error_redirect
    flash[:error] = I18n.t('checkout.errors.full_session', session_details: current_learning_item.lms_name)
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
    if current_tenant.has_lms?
      IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
        learner: current_user,
        locale: I18n.locale,
        products_learning_items:,
        payment_transaction: nil
      )
    else
      Registration.create(
        user: current_user,
        product: current_product
      )
    end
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
