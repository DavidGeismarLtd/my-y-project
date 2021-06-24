class CartsController < ApplicationController
  include Cart
  skip_before_action :authenticate_user!

  def add
    binding.pry
    unless cart_includes_product(params[:product_id])
      cart.push(
        product_id: params[:product_id],
        session_id: params[:session_id]
      )
    end
    @items_count = cart.count
    respond_to do |format|
      format.html { redirect_back(fallback_location: '/') }
    end
  end

  def remove
    cart ||= []
    cart.delete_if do |item|
      item['product_id'] == params[:product_id]
    end
    @items_count = cart.count
    respond_to do |format|
      format.html { redirect_back fallback_location: '/' }
    end
  end

  def show
    @products_sessions = cart.map do |item|
      {
        product: Product.find(item[:product_id]),
        session: Session.find(item[:session_id])
      }
    end
  end

  def checkout
    if current_administrator
      flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
      redirect_to cart_path
    else
      StripeSessionsCreator.new(
        current_tenant,
        user_email: current_user.email,
        currency: cart_items.first[:product].price_currency,
        line_items:
          cart_items.map do |cart_item|
            {
              product_name: cart_item[:session].title,
              product_image_url: image_cover_url(cart_item),
              amount: cart_item[:product].price_cents,
              quantity: 1
            }
          end,
        host: app_host,
        metadata: {
          user_id: current_user.id,
          product_ids: cart_items.map do |item|
            item[:product].id
          end.join(', '),
          session_id: cart_items.map do |item|
            item[:session].id
          end.join(', ')
        }
      ).perform
    end
  end

  private

  def cart_items
    @cart_items = cart.map(&method(:build_cart_item))
  end

  def build_cart_item(item)
    {
      product: Product.find(item[:product_id]),
      session: Session.find(item[:session_id])
    }
  end

  def cart_includes_product(product_id)
    cart.pluck(:product_id).include?(product_id)
  end
end
