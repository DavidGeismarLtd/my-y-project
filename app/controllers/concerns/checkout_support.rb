module Stripe
  class PaymentModeMismatchError < StandardError; end
end

module CheckoutSupport
  extend ActiveSupport::Concern

  def on_error_path
    return cart_path(I18n.locale) if params[:controller] == 'cart_checkouts'

    return products_path(I18n.locale) unless params[:checkout]['product_id']

    product = Product.find(params[:checkout]['product_id'])
    return product_path(I18n.locale, product) if product

    products_path(I18n.locale)
  end

  def redirect_to_payment_processor_checkout
    case ActsAsTenant.current_tenant.payment_processor
    when 'stripe' then redirect_to_stripe_checkout
    when 'paystack' then redirect_to_paystack_checkout
    end
  end

  def redirect_to_paystack_checkout
    find_or_create_paystack_customer
    redirect_to(paystack_checkout_url, allow_other_host: true)
  end

  def find_or_create_paystack_customer
    Paystack::FindOrCreateCustomerService.call(
      billable:,
      paystack_mode: 'test'
    )
  end

  def billable
    if current_user.respond_to?(:organization) && current_user.organization
      current_user.organization
    else
      current_user
    end
  end

  def paystack_checkout_url
    Paystack::Transactions::InitializeService.call(
      user: current_user,
      account: ActsAsTenant.current_tenant,
      cart: session["#{checkout_type}_#{ActsAsTenant.current_tenant.id}"].map(&:symbolize_keys),
      currency: session["tenant_#{ActsAsTenant.current_tenant.id}_currency"],
      payment_mode: 'test'
    )
  end

  def redirect_to_stripe_checkout
    redirect_path = current_tenant.stripe_checkout_ui_mode_embedded? ? stripe_embedded_checkout_path(checkout_type:) : stripe_session.url
    redirect_to(redirect_path, allow_other_host: true)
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
    # log session details for debugging
    Rails.logger.info "Creating CheckoutService for user: #{current_user&.email}, checkout_type: #{checkout_type}, session: #{session.inspect}"
    @checkout ||= CheckoutService.new(
      user: current_user,
      checkout_type:,
      session:,
      account: ActsAsTenant.current_tenant
    )
  end

  def checkout_type
    # this method should be implemented in the including controller
    raise NotImplementedError, 'You must implement the checkout_type method in your controller'
  end
end
