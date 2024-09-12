require 'httparty'
class AccountsController < ApplicationController
  include HubspotSupport
  include StripeSupport
  before_action :authenticate_request, only: %i[create_demo_account create_rise_up_account]
  skip_before_action :redirect_maglev_home_to_default_locale, raise: false,
                                                              only: %i[validate_email validate_subdomain create_demo_account create create_rise_up_account]
  skip_before_action :fetch_maglev_site_scoped_sections, raise: false,
                                                         only: %i[validate_email validate_subdomain create_demo_account create create_rise_up_account]
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :set_locale,
                     only: %i[validate_email validate_subdomain create_demo_account create_rise_up_account create]
  skip_before_action :set_global_editables, raise: false,
                                            only: %i[validate_email validate_subdomain create_rise_up_account create_demo_account create]
  skip_before_action :set_datalayer_actions, raise: false
  skip_before_action :set_currency, raise: false
  skip_before_action :verify_authenticity_token, raise: false
  skip_before_action :set_locale, raise: false,
                                  only: %i[validate_email validate_subdomain create_demo_account create_rise_up_account create]
  skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?, raise: false,
                                                                         only: %i[validate_email validate_subdomain create_demo_account create_rise_up_account create]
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

  # partner ID

  def create_rise_up_account
    ActsAsTenant.without_tenant do
      DemoAccountMailer.with(request_body: request.body.read).new_rise_up_demo_account_attempt_creation.deliver_later

      subdomain = params['yunoo_subdomain'].downcase
      existing_account = Account.find_by(subdomain:, domain: ENV.fetch('APP_DOMAIN'))
      # decode rise_up_base_url rise_up_private_api_key rise_up_public_api_key rise_up_sso_secret
      # with ENV.fetch('RISE_UP_ENCRYPTION_KEY')

      rise_up_base_url = params['rise_up_base_url']
      rise_up_private_api_key = params['rise_up_private_api_key']
      rise_up_public_api_key = params['rise_up_public_api_key']
      rise_up_sso_secret = params['rise_up_sso_secret']

      #  check if the domain exists before launching the account creation
      account = if existing_account.present?
                  existing_account
                else
                  AccountCreationService.call(
                    subdomain:,
                    account_owner_email: params['account_owner_email'],
                    default_language_code: determine_default_language_code,
                    default_currency_code: determine_default_currency,
                    with_lms_sync: true,
                    lms_type: 'rise_up',
                    with_maglev: false,
                    enterprise_features: false,
                    with_stripe_sync: false,
                    logo_url: params['logo_url'] || nil,
                    rise_up_base_url: params['rise_up_base_url'],
                    rise_up_private_api_key:,
                    rise_up_public_api_key:,
                    rise_up_sso_secret:,
                    rise_up_session_mode: params['rise_up_session_mode'] || 'session_group',
                    extra_language_codes: params['extra_language_codes'] || [],
                    extra_currency_codes: params['extra_currency_codes'] || []
                  )
                end

      if account.persisted?
        # PATCH https://api.lemlist.com/api/campaigns/:campaignId/leads/:email
        # perform an patch call to this endpoint to update the campaign with the new email
        # and the new first name
        if params['campaignId'].present? && params['email'].present?
          update_lead_with_yunoo_demo_account_url_on_lemlist(
            params['campaignId'],
            params['email'],
            account.full_domain_with_protocol
          )
        end

        render json: { status: 'success', message: 'Demo account created' }, status: :ok
      else
        render json: { status: 'error', message: 'Failed to create account' }, status: :unprocessable_entity
      end
    end
  end

  def create_demo_account
    ActsAsTenant.without_tenant do
      DemoAccountMailer.with(request_body: request.body.read).new_demo_account_attempt_creation.deliver_later
      company_domain = params['companyDomain'] || params['Domain']
      return unless company_domain.present?

      subdomain = params['yunoo_subdomain'] || params['companyName']&.parameterize&.downcase || company_domain&.parameterize&.downcase
      existing_account = Account.find_by(subdomain:, domain: ENV.fetch('APP_DOMAIN'))
      #  check if the domain exists before launching the account creation
      account = if existing_account.present?
                  existing_account
                else
                  DemoAccountCreationService.call(
                    subdomain:,
                    account_owner_email: 'davidgeismar@yunoo.io',
                    default_language_code: determine_default_language_code,
                    default_currency_code: determine_default_currency,
                    with_lms_sync: params['with_lms_sync'] || true,
                    lms_type: params['lms_type'] || 'three_sixty_learning',
                    with_maglev: params['with_maglev'] || false,
                    enterprise_features: params['enterprise_features'] || false,
                    with_stripe_sync: params['with_stripe_sync'] || true,
                    company_domain:,
                    logo_url: params['logo_url'] || nil,
                    openai: params['openai'] || true,
                    context: params['context'] || nil,
                    industry: params['industry'] || nil,
                    extra_language_codes: params['extra_language_codes'] || [],
                    extra_currency_codes: params['extra_currency_codes'] || []
                  )
                end

      if account.persisted?
        # PATCH https://api.lemlist.com/api/campaigns/:campaignId/leads/:email
        # perform an patch call to this endpoint to update the campaign with the new email
        # and the new first name
        if params['campaignId'].present? && params['email'].present?
          update_lead_with_yunoo_demo_account_url_on_lemlist(
            params['campaignId'],
            params['email'],
            account.full_domain_with_protocol
          )
        end

        render json: { status: 'success', message: 'Demo account created' }, status: :ok
      else
        render json: { status: 'error', message: 'Failed to create account' }, status: :unprocessable_entity
      end
    end
  end

  def determine_default_language_code
    if params['default_language_code'].present?
      params['default_language_code']
    elsif params['country']
      case params['country']
      when 'United Kingdom', 'Ireland', 'Australia', 'New Zealand', 'Canada', 'United States'
        'en'
      when 'France', 'Belgium', 'Switzerland', 'Canada'
        'fr'
      end
    else
      'fr'
    end
  end

  def determine_default_currency
    if params['default_currency_code'].present?
      params['default_currency_code']
    elsif params['country']
      case params['country']
      when 'United Kingdom', 'Ireland'
        'GBP'
      when 'Australia'
        'AUD'
      when 'New Zealand'
        'NZD'
      when 'Canada'
        'CAD'
      when 'United States'
        'USD'
      when 'France'
        'EUR'
      when 'Belgium'
        'EUR'
      when 'Switzerland'
        'CHF'
      end
    else
      'EUR'
    end
  end

  def update_lead_with_yunoo_demo_account_url_on_lemlist(campaign_id, lead_email, yunoo_demo_url)
    # Set the base URL for Lemlist API
    base_url = 'https://api.lemlist.com/api'

    # Set the headers
    headers = {
      'Content-Type' => 'application/json'
    }

    # Set the body of the request
    body = {
      yunoo_demo_url:
    }.to_json

    # Make the PATCH request
    response = HTTParty.patch(
      "#{base_url}/campaigns/#{campaign_id}/leads/#{URI.encode_www_form_component(lead_email)}?access_token=#{ENV.fetch('LEMLIST_API_KEY')}",
      headers:,
      body:
    )

    # Check the response
    if response.code == 200
      puts 'Lead updated successfully:'
      puts response.body
    else
      puts "Error: #{response.code}"
      puts response.body
    end
  end

  def create
    # recaptcha_valid = verify_recaptcha(response: params['g-recaptcha-response'])
    # if !recaptcha_valid
    #   return render_registration_form
    # end
    add_contact_to_hubspot_list('1', account_params[:email]) if Rails.env.production?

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

  def decrypt_data(encrypted_data, iv, tag, secret)
    decipher = OpenSSL::Cipher.new('aes-256-gcm')
    decipher.decrypt
    decipher.iv = Base64.decode64(iv)
    decipher.key = secret
    decipher.auth_tag = Base64.decode64(tag)

    decipher.update(Base64.decode64(encrypted_data)) + decipher.final
  end

  def render_registration_form
    @hide_footer = true
    @hide_header = true
    @registration_form = MagicForms::Form.find_by_name('yunoo_registration')
    render :new
  end

  def verify_recaptcha(response:)
    secret_key = ENV.fetch('RECAPTCHA_SECRET_KEY')
    verify_url = 'https://www.google.com/recaptcha/api/siteverify'
    uri = URI.parse(verify_url)
    response = Net::HTTP.post_form(uri, secret: secret_key, response:)
    result = JSON.parse(response.body)
    result['success']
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
