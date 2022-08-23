module CheckoutSupport
  extend ActiveSupport::Concern
  included do
    include StripeSupport
    skip_before_action :authenticate_user!
  end

  def on_error_path
    return cart_path(I18n.locale) if params[:controller] == 'cart_checkouts'

    return products_path(I18n.locale) unless params[:checkout]['product_id']

    product = Product.find(params[:checkout]['product_id'])
    return product_path(I18n.locale, product) if product

    products_path(I18n.locale)
  end

  def redirect_to_stripe_checkout
    redirect_to(stripe_session.url, allow_other_host: true)
  rescue Stripe::APIError => e
    flash[:error] = I18n.t('checkout.errors.stripe.api_error')
    Sentry.capture_exception(e)
    redirect_to on_error_path
  rescue Stripe::InvalidRequestError, Stripe::PaymentModeMismatchError => e
    flash[:error] = stripe_invalid_request_error_flash(e.message)
    Sentry.capture_exception(e)
    redirect_to on_error_path
  end

  def stripe_invalid_request_error_flash(message)
    Stripe::YunooExceptions::HandleInvalidRequestErrorMessageService.call(
      message
    )
  end

  def stripe_session
    @stripe_session ||= checkout.stripe_session
  end

  def checkout
    @checkout ||= CheckoutService.new(
      user: current_user,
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
