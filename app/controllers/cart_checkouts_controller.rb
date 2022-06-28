class CartCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?
    # binding.pry
    # if request.xhr?
    #   binding.pry
    #   session["cart_#{current_tenant.id}"] = session_cart_params
    #   return render :head, :200
    # end
    case checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path(
        I18n.locale,
        checkout_type: 'cart'
      )
    when :ready_to_checkout
      if cart.valid?
        session["cart_#{current_tenant.id}"] = session_cart_params
      else
        flash[:error] = cart.errors.full_message.join(', ')
        return redirect_to cart_path
      end
      return head :ok if request.xhr?

      redirect_to_stripe_checkout
    end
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

  def cart_items_attributes_from_session
    {
      cart_items_attributes: session["cart_#{current_tenant.id}"]
    }
  end

  def session_cart_params
    if cart_params[:cart_items_attributes].is_a?(ActionController::Parameters)
      cart_params[:cart_items_attributes].to_h.values
    else
      cart_params[:cart_items_attributes].map(&:symbolize_keys)
    end
  end
end
