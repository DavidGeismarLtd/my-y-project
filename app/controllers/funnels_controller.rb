class FunnelsController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cart, only: [:checkout]
  before_action :set_checkout, only: [:checkout]
  include Cart

  def checkout
    if current_administrator
      flash[:notice] = "Vous ne pouvez pas acheter de formation en tant qu'administrateur"
      program = Product.find(add_to_cart_params.first[:product_id]).item
      redirect_to program_path(program.id) and return
    end
    case @checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path
    when :ready_to_checkout
      @stripe_session = stripe_session
    end
  end

  private

  def set_cart
    self.cart = add_to_cart_params unless add_to_cart_params.empty?
  end

  # TODO: remove if unused
  def set_checkout
    @checkout = Checkout.new(
      customer: current_user,
      cart: cart
    )
  end

  def add_to_cart_params
    return [] unless params[:add_to_cart].present?

    if params[:add_to_cart]['product_id'].starts_with?('product')
      session_id = params[:add_to_cart]['product_id'].split('-').last
      product_id = params[:add_to_cart]['product_id'].split('-')[1]
      # TODO: change how this works :( should be completely rethought to handle default program price
      params[:add_to_cart]['product_id'] = product_id
      params[:add_to_cart]['session_id'] = session_id
    end
    [params[:add_to_cart].permit(%i[product_id session_id]).to_h.symbolize_keys]
  end

  def cart_items
    @cart_items = cart.map(&method(:build_cart_item))
  end

  def build_cart_item(item)
    {
      product: Product.find(item[:product_id]),
      session: Session.find(item[:session_id])
    }
  end

  def stripe_session
    # find_or_create_stripe_customer
    StripeSessionsCreator.new(
      line_items:
        cart_items.map do |cart_item|
          {
            product_name: cart_item[:session].title,
            product_image_url: image_cover_url(cart_item),
            amount: cart_item[:product].price_in_cents,
            quantity: 1
          }
        end,
      host: "#{current_tenant.subdomain}.yunoo.io",
      metadata: {
        user_id: current_user.id,
        product_ids: cart_items.map { |item| item[:product].id }.join(', '),
        session_id: cart_items.map { |item| item[:session].id }.join(', ')
      },
      account: current_tenant
    ).perform
  end

  def image_cover_url(cart_item)
    cart_item[:product].item.image_cover.attached? ? url_for(cart_item.item.image_cover) : 'http://localhost:3000/rails/active_storage/blobs/eyJfcmFpbHMiOnsibWVzc2FnZSI6IkJBaHBBWlk9IiwiZXhwIjpudWxsLCJwdXIiOiJibG9iX2lkIn19--db730d4664e684fec32f469b90e78ddd458b0916/104069601_l.jpg'
  end

  def find_or_create_stripe_customer
    StripeFindOrCreateCustomer.perform(current_user)
  end
end
