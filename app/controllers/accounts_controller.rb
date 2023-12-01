class AccountsController < ApplicationController
  include StripeSupport
  skip_before_action :authenticate_user!

  def new
    @hide_header = true

    @registration_form = Form.find_by_name('yunoo_registration')
  end

  def validate_email
    email_taken = AccountOwner.unscoped.exists?(email: params[:account][:email])
    render json: { isValid: !email_taken }
  end

  def validate_subdomain
    subdomain_taken = Account.unscoped.exists?(subdomain: params[:account][:subdomain])
    render json: { isValid: !subdomain_taken }
  end

  #  id                                                 :bigint           not null, primary key
  #  auto_sync                                          :boolean          default(FALSE)
  #  demo_status                                        :boolean          default(FALSE)
  #  domain                                             :string           default("yunoo.io")
  #  email                                              :string
  #  human_name                                         :string
  #  last_lms_sync_date                                 :datetime
  #  lms_type                                           :string
  #  name                                               :string
  #  registration_request_data_config                   :jsonb            not null
  #  sitemap_url                                        :string
  #  status                                             :string           default("created")
  #  stripe_account_mode                                :string           default("live")
  #  stripe_payment_mode                                :string           default("test")
  #  subdomain                                          :string
  #  created_at                                         :datetime         not null
  #  updated_at                                         :datetime         not null
  #  account_owner_id                                   :integer
  #  individual_stripe_customer_portal_configuration_id :string
  #  yunoo_google_analytics_measurement_id              :string
  #  yunoo_google_tag_manager_container_id              :string
  #
  def create
    @account = ::SelfRegisterAccountCreationService.call(
      account_owner_email: account_params[:email],
      enterprise_features: account_params[:enterprise_features],
      subdomain: account_params[:subdomain],
      lms_type: account_params[:lms_type],
      default_language_code: account_params[:default_language_code_x],
      default_currency_code: account_params[:default_currency_code_x]
    )
    @account.update_form_result(params[:form_result_id]) if params[:form_result_id].present?
    redirect_to stripe_checkout_session.url, allow_other_host: true
  end

  def thank_you; end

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
      success_url: 'http://app.lvh.me:3000/register/payment/success?session_id={CHECKOUT_SESSION_ID}',
      billing_address_collection: 'required',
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
      metadata: {
        checkout_type: 'yunoo_subscription',
        account_id: @account.id
      }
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
