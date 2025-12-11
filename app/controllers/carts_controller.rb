class CartsController < ApplicationController
  include DatalayerSupport
  include CartSupport
  helper_method :cart_items_for_gtm
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token, only: :add

  def add
    authorize :cart, :add?
    if learning_item_has_available_seats
      if cart_includes_product(checkout_params[:product_id])
        flash[:error] = I18n.t(
          'checkout.errors.cart_already_includes_item',
          session_details: product.yunoo_title
        )
      else
        add_item_to_session
        flash[:success] = I18n.t(
          'views.cart.show.alert.added_successfully',
          item_name: product.yunoo_title
        )
      end
    else
      flash[:error] = I18n.t(
        'checkout.errors.full_session',
        session_details: product.yunoo_title
      )
    end
    @items_count = cart.cart_items.count
    redirect_back(fallback_location: root_path)
  end

  def reset
    # First create a temporary cart to determine the actual display currency
    temp_cart = Cart.new(
      cart_items_attributes: cart_params[:cart_items_attributes],
      currency: session["tenant_#{current_tenant.id}_currency"]
    )

    # Use the display currency from the cart (which includes fallback logic)
    display_currency = temp_cart.display_currency || current_tenant.default_currency_code

    # Update cart item currencies to use the display currency
    # Convert ActionController::Parameters to array of values, then map
    cart_items_with_correct_currency = cart_params[:cart_items_attributes].values.map do |cart_item_attrs|
      cart_item_attrs.merge(currency: display_currency)
    end

    # Create the final cart with the correct display currency
    cart = Cart.new(
      cart_items_attributes: cart_items_with_correct_currency,
      currency: display_currency
    )

    session["cart_#{current_tenant.id}"] = cart.serialize
    render json: cart.serialize_with_total_without_tax
  end

  def update
    # should I update session here or in model
    @cart = Cart.new(cart_params.merge!(currency: session["tenant_#{current_tenant.id}_currency"]))
    session["cart_#{current_tenant.id}"] = @cart.to_session
  end

  def remove
    cart ||= []
    session["cart_#{current_tenant.id}"].delete_if do |item|
      item['product_id'] == params[:product_id]
    end
    @items_count = cart.count
    flash[:success] = I18n.t(
      'views.cart.show.alert.removed_successfully',
      item_name: product.yunoo_title
    )
    redirect_to cart_path
  end

  def show
    if current_tenant.name == "riseupcontent"
      @opportunity = Opportunity.new
    end

    @cart = Cart.new(session_cart_params)
  end

  private

  def learning_item_has_available_seats
    SessionHasAvailableSeatsService.call(
      learning_item_global_id: checkout_params[:learning_item_global_id]
    )
  end

  def serialized_cart
    Cart.new(
      cart_items_attributes: cart_params[:cart_items_attributes],
      currency: session["tenant_#{current_tenant.id}_currency"]
    ).serialize
  end

  def add_item_to_session
    session["cart_#{current_tenant.id}"] ||= []
    session["cart_#{current_tenant.id}"].push(
      checkout_params
    )
  end

  def cart_params
    params[:cart][:cart_items_attributes].each do |_, cart_item_attributes|
      cart_item_attributes[:currency] ||= session["tenant_#{current_tenant.id}_currency"]
    end

    params
      .require(:cart)
      .permit(
        cart_items_attributes: %i[product_id learning_item_global_id quantity currency]
      )
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate checkout_params[:learning_item_global_id]
  end

  def product
    @product ||= Product.find(params[:product_id] || checkout_params[:product_id])
  end

  def checkout_params
    return [] unless params[:checkout].present?

    params[:checkout]
      .permit(%i[product_id learning_item_global_id quantity])
      .to_h
      .symbolize_keys
  end
end
