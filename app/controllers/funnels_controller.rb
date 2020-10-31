class FunnelsController < ApplicationController
  before_action :set_cart, only: [:checkout]
  before_action :set_checkout, only: [:checkout]
  include Cart

  def checkout
    case @checkout.current_step
    when :sign_up
    when :billing_address
      @user = current_user
      @address = Address.new
    when :checkout_summary
      stripe_session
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
    if new_user_params.present?
      user = User.create(new_user_params)
      if user.valid?
        Rails.logger.info "New user valid #{new_user_params[:email]}"
        sign_in user
        user
      else
        Rails.logger.info "Account could not be created for user #{new_user_params[:email]}"
        flash[:error] = 'Votre compte n\'a pas pu être créé'
        nil
      end
    end
  end

  def new_address
    if new_address_params.present?
      address = Address.create(new_address_params)
      if address.valid?
        Rails.logger.info "New Address is valid"
        current_user.reload
        current_user.address
      else
        Rails.logger.info "Address could not be created"
        flash[:error] = 'Votre compte n\'a pas pu être créé'
        nil
      end
    end
  end

  def add_to_cart_params
    return [] unless params[:add_to_cart].present?
    [params[:add_to_cart].permit([:product_id]).to_h.symbolize_keys]
  end

  def cart_items
    # TODO we should have a product model associated to the Program model
    # A polymorphic association would be awesome enabling us to sell anything
    # This would then be easier to separate ecommerce and educationnal concerns
    @cart_items = cart.map do |item|
      Program.find(item[:product_id])
    end
  end

  def stripe_session
    @stripe_session = StripeSessionsCreator.new(
      customer: find_or_create_stripe_customer,
      line_items:
        cart_items.map do |item|
          image_cover_url = item.image_cover.attached? ? url_for(item.image_cover) : nil
          {
            product_name: item.title,
            product_image_url: image_cover_url,
            amount: item.price_in_cents,
            quantity: 1
          }
        end,
      host: !Rails.env.production? ? 'zedental.herokuapp.com' : 'localhost:3000'
    ).perform

    session[:stripe_session_id] = @stripe_session.id
    @stripe_session
  end

  def new_user_params
    params[:user]&.permit([
      :first_name,
      :last_name,
      :email,
      :password,
      :password_confirmation,
    ])
  end

  def new_address_params
    params[:address]&.permit([
      :user_id,
      :company_name,
      :line_1,
      :line_2,
      :zipcode,
      :city,
      :country,
      :first_name,
      :last_name,
      :country
    ])
  end

  def find_or_create_stripe_customer
    StripeFindOrCreateCustomer.perform(current_user)
  end
end
