class CartCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?
    case checkout.current_step
    when :sign_up
      redirect_to identify_user_path
    when :ready_to_checkout
      if cart.valid?
        session["cart_#{current_tenant.id}"] = session_cart_params
      else
        flash[:error] = cart.errors.full_message.join(', ')
        return redirect_to cart_path
      end
      redirect_to_stripe_checkout
    end
  end

  private

  def identify_user_path
    if current_tenant.has_enterprise_features
      return select_account_path(redirect_after_sign_in: redirect_after_sign_in_url)
    end

    new_user_registration_path(I18n.locale, checkout_type: 'cart')
  end

  def cart
    @cart ||= Cart.new(cart_params)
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

  def redirect_after_sign_in_url
    uri = URI.parse(request.original_url)
    new_query_ar = URI.decode_www_form(String(uri.query)) << %w[checkout_type cart]
    uri.query = URI.encode_www_form(new_query_ar)
    uri.to_s
  end

  def cart_items_attributes_from_session
    {
      cart_items_attributes: session["cart_#{current_tenant.id}"]
    }
  end
end
