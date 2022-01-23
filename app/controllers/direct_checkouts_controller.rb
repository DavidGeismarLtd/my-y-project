class DirectCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_checkout, only: :create

  def create
    prevent_administrator_checkout and return if current_user&.admin?

    case @checkout.current_step
    when :sign_up
      store_user_location!(checkout: checkout_params.first)
      redirect_to new_user_registration_path(checkout_process: true, checkout: checkout_params.first) and return
    when :ready_to_checkout
      session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
      @stripe_session = @checkout.stripe_session
    end
    render 'checkouts/checkout'
  end

  private

  def set_checkout
    @checkout = CheckoutService.new(
      continue_as_guest: params[:continue_as_guest],
      customer: current_or_guest_user,
      checkout_type: :direct_buy,
      shop: current_shop,
      session: session
    )
  end

  def prevent_administrator_checkout
    flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
    program = Product.find(
      checkout_params.first[:product_id]
    ).item
    redirect_to program_path(program.id)
  end

  def checkout_params
    return [] unless params[:checkout].present?

    if params[:checkout]['product_id'].starts_with?('product')
      session_id = params[:checkout]['product_id'].split('-').last
      product_id = params[:checkout]['product_id'].split('-')[1]
      # TODO: change how this works :( should be completely rethought to handle default program price
      params[:checkout]['product_id'] = product_id
      params[:checkout]['session_id'] = session_id
    end
    [params[:checkout].permit(%i[product_id session_id]).to_h.symbolize_keys]
  end
end
