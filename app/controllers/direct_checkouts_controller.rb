class DirectCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!

  def create
    guard_from_administrator_buy

    checkout = CheckoutService.new(
      customer: current_user,
      checkout_type: :direct_buy,
      session: session
    )
    case checkout.current_step
    when :sign_up
      store_user_location!
      redirect_to new_user_registration_path and return
    when :ready_to_checkout
      session[:direct_buy] = direct_buys_params
      @stripe_session = checkout.stripe_session
    end
    render 'checkouts/checkout'
  end

  private

  def guard_from_administrator_buy
    if current_administrator
      flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
      program = Product.find(
        direct_buys_params.first[:product_id]
      ).item
      redirect_to program_path(program.id) and return
    end
  end

  def direct_buys_params
    return [] unless params[:direct_buy].present?

    if params[:direct_buy]['product_id'].starts_with?('product')
      session_id = params[:direct_buy]['product_id'].split('-').last
      product_id = params[:direct_buy]['product_id'].split('-')[1]
      # TODO: change how this works :( should be completely rethought to handle default program price
      params[:direct_buy]['product_id'] = product_id
      params[:direct_buy]['session_id'] = session_id
    end
    [params[:direct_buy].permit(%i[product_id session_id]).to_h.symbolize_keys]
  end
end
