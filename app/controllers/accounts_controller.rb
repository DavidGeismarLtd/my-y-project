class AccountsController < ApplicationController
  include HubspotSupport
  include StripeSupport
  # before_action :authenticate_request, only: [:create_demo_account]
  skip_before_action :authenticate_user!
  skip_before_action :set_locale, only: %i[validate_email validate_subdomain create_demo_account create]

  def new
    @hide_header = true
    @account = Account.new
    @registration_form = MagicForms::Form.find_by_name('yunoo_registration')
    @hide_footer = true
  end

  def validate_email
    email_taken = AccountOwner.unscoped.exists?(email: params[:account][:email])
    render json: { isValid: !email_taken }
  end

  def validate_subdomain
    subdomain_taken = Account.unscoped.exists?(subdomain: params[:account][:subdomain])
    render json: { isValid: !subdomain_taken }
  end

  def create_demo_account
    DemoAccountMailer.with(request:, request_params: params).new_demo_account_email.deliver_later
    # Log basic request info
    logger.info "Request Method: #{request.method}"
    logger.info "Request Path: #{request.fullpath}"
    logger.info "Request IP: #{request.remote_ip}"
    logger.info "Request User Agent: #{request.user_agent}"

    # Log all request headers
    request.headers.each do |key, value|
      logger.info "Header: #{key} => #{value}"
    end

    # Log request parameters
    logger.info "Request Parameters: #{params.inspect}"

    # Log the request body for POST requests
    return unless request.post?

    request_body = request.raw_post
    logger.info "Request Body: #{request_body}"

    # ... rest of your action
    # Use strong parameters for incoming JSON data

    # demo_account_params = params.require(:demo_account).permit(
    #   :subdomain,
    #   :account_owner_email,
    #   :default_language_code,
    #   :default_currency_code,
    #   :lms_type,
    #   :with_maglev,
    #   :enterprise_features,
    #   :with_stripe_sync,
    #   :company_domain,
    #   :logo_url,
    #   :openai,
    #   :context,
    #   :industry,
    #   extra_language_codes: [],
    #   extra_currency_codes: []
    # )

    # # Pass the processed parameters directly to the service
    # service = DemoAccountCreationService.new(demo_account_params)

    # if service.call
    #   render json: { status: 'success', message: 'Demo account created' }, status: :ok
    # else
    #   render json: { status: 'error', message: 'Failed to create account' }, status: :unprocessable_entity
    # end
  end

  def create
    add_contact_to_hubspot_list('2', account_params[:email]) if Rails.env.production?

    @account = Account.new(
      email: account_params[:email],
      subdomain: account_params[:subdomain],
      name: account_params[:subdomain],
      human_name: account_params[:human_name],
      lms_type: account_params[:lms_type],
      domain: ENV.fetch('APP_DOMAIN')
    )
    if @account.valid?
      # send an email to me
      AccountMailer.with(
        email: @account.email,
        human_name: @account.human_name,
        subdomain: @account.subdomain,
        lms_type: @account.lms_type
      ).new_subscription_attempt_email.deliver_later
      redirect_to stripe_checkout_session.url, allow_other_host: true
    else
      @hide_footer = true
      @hide_header = true
      @registration_form = MagicForms::Form.find_by_name('yunoo_registration')
      render :new
    end
  end

  def thank_you; end

  private

  def authenticate_request
    # Implement your authentication logic here
    # For example, checking an API key in the request headers
    api_key = request.headers['YUNOO-API-Key']
    head :unauthorized unless api_key && api_key == ENV.fetch('YUNOO_API_KEY')
  end

  def stripe_payment_link
    if @account.enterprise_features
      ENV.fetch('STRIPE_PREMIUM_PAYMENT_LINK')
    else
      ENV.fetch('STRIPE_ESSENTIAL_PAYMENT_LINK')
    end
  end

  def stripe_checkout_session
    Stripe::Checkout::Session.create(
      stripe_checkout_session_params,
      stripe_headers
    )
  end

  def stripe_headers
    stripe_secret = if Rails.env.production?
                      ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
                    else
                      ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY')
                    end
    {
      stripe_account: ENV.fetch('STRIPE_PLATFORM_ACCOUNT_ID'),
      api_key: stripe_secret
    }
  end

  def stripe_checkout_session_params
    {
      success_url: self_register_thank_you_url(
        locale: I18n.locale,
        subdomain: 'app',
        host: ENV.fetch('APP_DOMAIN'),
        protocol: Rails.env.production? ? 'https' : 'http',
        port: Rails.env.production? ? nil : 3000
      ),
      cancel_url: new_account_url(
        locale: I18n.locale,
        subdomain: 'app',
        host: ENV.fetch('APP_DOMAIN'),
        protocol: Rails.env.production? ? 'https' : 'http',
        port: Rails.env.production? ? nil : 3000
      ),
      billing_address_collection: 'required',
      customer_email: account_params[:email],
      locale: I18n.locale.to_s,
      mode: 'subscription',
      payment_method_types: ['card'],
      allow_promotion_codes: true,
      line_items: [{
        price: stripe_price,
        quantity: 1
      }],
      subscription_data: {
        trial_settings: { end_behavior: { missing_payment_method: 'cancel' } },
        trial_period_days: 30
      },
      payment_method_collection: 'if_required',
      tax_id_collection: {
        enabled: true
      },
      consent_collection: {
        # promotions: 'auto',
        terms_of_service: 'required'
      },
      metadata: stripe_metadata
    }
  end

  def stripe_metadata
    {
      account_id: current_tenant.id,
      checkout_type: 'yunoo_subscription',
      email: account_params[:email],
      enterprise_features: account_params[:enterprise_features],
      subdomain: account_params[:subdomain],
      lms_type: account_params[:lms_type],
      default_language_code: account_params[:default_language_code_x],
      default_currency_code: account_params[:default_currency_code_x]
    }
  end

  def stripe_price
    if account_params[:enterprise_features] == 1
      ENV.fetch('YUNOO_PREMIUM_STRIPE_PRICE')
    else
      ENV.fetch('YUNOO_ESSENTIAL_STRIPE_PRICE')
    end
  end

  def account_params
    params.require(:account).permit(:email, :subdomain, :lms_type, :default_language_code_x, :default_currency_code_x)
  end
end
