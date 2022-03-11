class DirectCheckoutsController < ApplicationController
  include CheckoutSupport

  def create
    authorize :checkout, :create?

    case @checkout.current_step
    when :sign_up
      store_user_location!(checkout: checkout_params.first)
      redirect_to new_user_registration_path(checkout_type: 'direct', checkout: checkout_params.first) and return
    when :ready_to_checkout
      if current_product.free
        handle_free_product
        redirect_to thank_you_path and return
      end
      session["direct_buy_#{current_tenant.id}"] = checkout_params.to_a
      begin
        @stripe_session = @checkout.stripe_session
        redirect_to(@stripe_session.url, allow_other_host: true) and return
      rescue Stripe::APIError => e
        flash[:error] = I18n.t('checkout.errors.stripe.api_error')
        Sentry.capture_exception(e)
        redirect_to on_error_path and return
      rescue Stripe::InvalidRequestError => e
        if e.message.include?('was a test account created with a testmode key, and therefore can only be used with testmode keys.')
          flash[:error] = I18n.t('checkout.errors.stripe.live_key_for_test_account_mismatch')
        elsif e.message.include?('a similar object exists in test mode, but a live mode key was used to make this request.')
          flash[:error] = I18n.t('checkout.errors.stripe.live_key_for_test_user_mismatch')
        else
          flash[:error] = I18n.t('checkout.errors.stripe.invalid_request', error: e.message)
        end
        Sentry.capture_exception(e)
        redirect_to on_error_path and return
      end
    end
  end

  private

  def current_product
    @current_product ||= Product.find(checkout_params.first[:product_id])
  end

  def current_session
    @current_session ||= Session.find(checkout_params.first[:session_id])
  end

  def current_group
    @current_group ||= Group.find(checkout_params.first[:group_id])
  end

  def handle_free_product
    LmsRegistrationService.new(
      user_id: current_user,
      session_ids: [current_session.id],
      group_ids: [current_group.id],
      user_locale: I18n.locale,
      product_ids: [current_product.id],
      payment_transaction_id: nil
    ).perform
  end

  def checkout_params
    return [] unless params[:checkout].present?

    [params[:checkout].permit(%i[product_id session_id group_id]).to_h.symbolize_keys]
  end
end
