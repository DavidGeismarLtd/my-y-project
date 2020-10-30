class FunnelsController < ApplicationController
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

  def set_checkout
    set_cart(add_to_cart_params) unless add_to_cart_params.empty?
    if current_user.nil? && new_user_params.present?
      user = User.new(new_user_params)
      if user.save
        sign_in User.find_by(email: new_user_params[:email])
      else
        # TODO, put a logger here
        flash[:error] = 'Votre compte n\'a pas pu être créé'
      end
    elsif current_user&.address.nil? && new_address_params.present?
      Address.create!(new_address_params)
      current_user.reload
    end

    @checkout = Checkout.new(
      customer: current_user,
      billing_address: current_user&.address,
      cart: get_cart
    )
  end

  def add_to_cart_params
    return [] unless params[:add_to_cart].present?
    [params[:add_to_cart].permit([:product_id]).to_h.symbolize_keys]
  end

  def cart_items
    # TODO we should have a product model associated to the Program model
    # A polymorphic association would be awesome enabling us to sell anything
    # This would then be easier to separate ecommerce and educationnal concerns
    @cart_items = get_cart.map do |item|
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
