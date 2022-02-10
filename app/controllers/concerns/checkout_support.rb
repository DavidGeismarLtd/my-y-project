module CheckoutSupport
  extend ActiveSupport::Concern
  included do
    include StripeSupport
    skip_before_action :authenticate_user!
    before_action :set_checkout, only: :create
  end

  def on_error_path
    return cart_path if params[:controller] == 'cart_checkouts'

    return programs_path unless params[:checkout]['session_id']

    session = Session.find(params[:checkout]['session_id'])
    return program_path(session.program) if session

    programs_path
  end

  def set_checkout
    @checkout ||= CheckoutService.new(
      continue_as_guest: params[:continue_as_guest],
      customer: current_user || guest_user,
      checkout_type: checkout_type,
      shop: current_shop,
      session: session
    )
  end

  def checkout_type
    return :direct_buy if params[:controller] == 'direct_checkouts'

    :cart
  end
end
