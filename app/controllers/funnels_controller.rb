class FunnelsController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cart, only: [:checkout]
  before_action :set_checkout, only: [:checkout]
  include Cart

  def checkout
    case @checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path
    when :billing_address
      @user = current_user
      @address = Address.new
    when :ready_to_checkout
      respond_to do |format|
        format.js { render :checkout, locals: { stripe_session: stripe_session } }
        format.html { render :redirect_to_checkout, locals: { stripe_session: stripe_session } }
      end
    end
  end

  private

  def set_cart
    self.cart = add_to_cart_params unless add_to_cart_params.empty?
  end

  def set_checkout
    @checkout = Checkout.new(
      customer: current_user || new_user,
      billing_address: current_user&.address || new_address,
      cart: cart
    )
  end

  def new_user
    return false unless new_user_params.present?

    user = User.new(new_user_params)
    if user.save
      Rails.logger.info "New user valid #{new_user_params[:email]}"
      sign_in user
      user
    else
      Rails.logger.info "Account could not be created for user #{new_user_params[:email]}"
      flash[:error] = 'Votre compte n\'a pas pu être créé'
      nil
    end
  end

  def new_address
    return false unless new_address_params.present?

    address = Address.create(new_address_params)
    if address.valid?
      Rails.logger.info 'New Address is valid'
      current_user.reload
      current_user.address
    else
      Rails.logger.info 'Address could not be created'
      flash[:error] = 'Votre adresse n\'est pas valide'
      nil
    end
  end

  def add_to_cart_params
    return [] unless params[:add_to_cart].present?

    [params[:add_to_cart].permit([:product_id]).to_h.symbolize_keys]
  end

  def cart_items
    @cart_items = cart.map do |item|
      Product.find(item[:product_id])
    end
  end

  def stripe_session
    # find_or_create_stripe_customer
    StripeSessionsCreator.new(
      customer_email: current_user.email,
      line_items:
        cart_items.map do |cart_item|
          image_cover_url = cart_item.item.image_cover.attached? ? url_for(cart_item.item.image_cover) : nil
          {
            product_name: cart_item.item.title,
            product_image_url: image_cover_url,
            amount: cart_item.price_in_cents,
            quantity: 1
          }
        end,
      host: ENV.fetch('STRIPE_DOMAIN'),
      metadata: {
        user_id: current_user.id,
        product_ids: cart_items.pluck(:id).join(', ')
      }
    ).perform
  end

  def new_user_params
    params[:user]&.permit(
      %i[
        first_name
        last_name
        email
        password
        password_confirmation
      ]
    )
  end

  def new_address_params
    params[:address]&.permit(
      %i[
        user_id
        company_name
        line_1
        line_2
        zipcode
        city
        country
        first_name
        last_name
        country
      ]
    )
  end

  def find_or_create_stripe_customer
    StripeFindOrCreateCustomer.perform(current_user)
  end
end
