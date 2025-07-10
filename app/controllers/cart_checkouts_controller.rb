class CartCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!
  include CheckoutSupport

  def create
    authorize :checkout, :create?
    case checkout.current_step
    when :sign_up
      # request is post here so we force storing user_location
      # in order to properly redirect to checkout path
      # then we use session[cart] to build the cart
      store_user_location!
      redirect_to identify_user_path
    when :ready_to_checkout
      if cart.valid?
        session["cart_#{current_tenant.id}"] = session_cart_params
      else
        flash[:error] = cart.errors.full_message.join(', ')
        return redirect_to cart_path
      end
      redirect_to_payment_processor_checkout
    end
  end

  private

  def identify_user_path
    return select_account_path(checkout_type: 'direct') if current_tenant.has_enterprise_features

    new_user_registration_path(I18n.locale, checkout_type: 'cart')
  end

  def cart
    @cart ||= Cart.new(cart_params.merge!(currency: session["tenant_#{current_tenant.id}_currency"]))
  end

  def cart_params
    if params[:cart]
      params.require(:cart)
            .permit(
              cart_items_attributes: %i[product_id quantity learning_item_global_id]
            )
    else
      cart_items_attributes_from_session
    end
  end

  def session_cart_params
    if cart_params[:cart_items_attributes].is_a?(ActionController::Parameters)
      cart_params[:cart_items_attributes].to_h.values
    else
      cart_params[:cart_items_attributes].map(&:symbolize_keys)
    end
  end

  def cart_items_attributes_from_session
    {
      cart_items_attributes: session["cart_#{current_tenant.id}"]
    }
  end
end
