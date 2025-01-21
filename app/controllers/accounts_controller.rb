require 'httparty'
class AccountsController < ApplicationController
  include HubspotSupport
  include StripeSupport
  skip_before_action :redirect_maglev_home_to_default_locale, raise: false,
                                                              only: %i[validate_email validate_subdomain create]
  skip_before_action :fetch_maglev_site_scoped_sections, raise: false,
                                                         only: %i[validate_email validate_subdomain create]
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :set_locale,
                     only: %i[validate_email validate_subdomain create]
  skip_before_action :set_global_editables, raise: false,
                                            only: %i[validate_email validate_subdomain create]
  skip_before_action :set_datalayer_actions, raise: false
  skip_before_action :set_currency, raise: false
  skip_before_action :verify_authenticity_token, raise: false
  skip_before_action :set_locale, raise: false,
                                  only: %i[validate_email validate_subdomain create_rise_up_account_test_payload create]
  skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?, raise: false,
                                                                         only: %i[validate_email validate_subdomain create]
  # skip_before_action :set_current_tenant_by_subdomain_and_domain, raise: false, only: %i[validate_email validate_subdomain create_demo_account create]
  skip_before_action :reset_direct_checkout_session, raise: false

  def new
    render layout: 'registration/application'
  end

  def validate_email
    email_taken = AccountOwner.unscoped.exists?(email: params[:account][:email])
    render json: { isValid: !email_taken }
  end

  def validate_subdomain
    subdomain_taken = Account.unscoped.exists?(subdomain: params[:account][:subdomain])
    render json: { isValid: !subdomain_taken }
  end

  def create
    @account = Account.new(
      email: account_params[:email],
      subdomain: account_params[:subdomain],
      name: account_params[:subdomain],
      human_name: account_params[:human_name],
      lms_type: account_params[:lms_type],
      domain: ENV.fetch('APP_DOMAIN')
    )
    return render_registration_form unless @account.valid?

    # send an email to me
    AccountMailer.with(
      email: @account.email,
      human_name: @account.human_name,
      subdomain: @account.subdomain,
      lms_type: @account.lms_type
    ).new_subscription_attempt_email.deliver_later
    redirect_to stripe_checkout_session.url, allow_other_host: true
  end

  def thank_you; end

  private

  def create_rise_up_account_test_payload_params
    params.permit(
      :email,
      :style_generation,
      :yunoo_subdomain,
      :account_owner_email,
      :rise_up_base_url,
      :rise_up_private_api_key,
      :rise_up_public_api_key,
      :rise_up_sso_secret,
      :rise_up_session_mode,
      :logo_url,
      :background_gradient_end,
      :background_gradient_start,
      :base_text_color,
      :btn_primary_background_color,
      :btn_primary_text_color,
      :btn_secondary_background_color,
      :btn_secondary_text_color,
      :btn_tertiary_background_color,
      :btn_tertiary_text_color,
      :callback_modal_background,
      :font_css_rule,
      :font_href,
      :tag_background_color,
      :tag_text_color,
      :text_color_on_gradient,
      :default_language_code,
      :default_currency_code,
      extra_language_codes: [],
      extra_currency_codes: []
    )
  end

  # Fetch and decrypt parameters from the request
  def fetch_and_decrypt_params(params)
    encrypted_data = params['encrypted_data']
    iv = params['iv']
    tag = params['tag']
    shared_secret = ENV.fetch('RISE_UP_ENCRYPTION_KEY')

    decrypted_data = decrypt_data(encrypted_data, iv, tag, shared_secret)
    JSON.parse(decrypted_data)
  end

  def decrypt_data(encrypted_data, iv, tag, secret)
    decipher = OpenSSL::Cipher.new('aes-256-gcm')
    decipher.decrypt
    decipher.iv = Base64.decode64(iv)
    decipher.key = secret
    decipher.auth_tag = Base64.decode64(tag)

    decipher.update(Base64.decode64(encrypted_data)) + decipher.final
  end

  def authenticate_request
    # Implement your authentication logic here
    # For example, checking an API key in the request headers
    api_key = params[:yunoo_api_key]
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
