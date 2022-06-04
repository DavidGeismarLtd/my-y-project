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
      if cart.valid?
        session["cart_#{current_tenant.id}"] = session_cart_params
      else
        flash[:error] = cart.errors.full_message.join(', ')
        return redirect_to cart_path
      end
      redirect_to_stripe_checkout
    end
  end

  def cart
    @cart ||= Cart.new(cart_params)
  end

  def cart_params
    params.require(:cart)
          .permit(
            cart_items_attributes: %i[product_id quantity learning_item_global_id]
          )
  end

  def session_cart_params
    cart_params[:cart_items_attributes].to_h.to_a.map(&:last)
  end
end
