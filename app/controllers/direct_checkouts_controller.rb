class DirectCheckoutsController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_checkout, only: :create

  def create
    authorize :checkout, :create?

    case @checkout.current_step
    when :sign_up
      store_user_location!(checkout: checkout_params.first)
      redirect_to new_user_registration_path(checkout_type: 'direct', checkout: checkout_params.first) and return
    when :ready_to_checkout
      session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
      begin
        @stripe_session = @checkout.stripe_session
      rescue Stripe::APIError => e
        Sentry.capture_exception(e)
        flash[:error] = 'Une erreur est survenue, veuillez réessayer dans quelques instants'
        redirect_to on_error_path and return
      end
    end
    render 'checkouts/checkout'
  end

  private

  def set_checkout
    @checkout = CheckoutService.new(
      continue_as_guest: params[:continue_as_guest],
      customer: current_user || guest_user,
      checkout_type: :direct_buy,
      shop: current_shop,
      session: session
    )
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

  def on_error_path
    return programs_path unless params[:checkout]['session_id']

    session = Session.find(params[:checkout]['session_id'])
    return program_path(session.program) if session

    programs_path
  end
end
