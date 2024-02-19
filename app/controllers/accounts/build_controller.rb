class Accounts::BuildController < ApplicationController
  include HubspotSupport
  layout 'registration/application'
  include Wicked::Wizard
  before_action :set_progress, only: [:show]
  skip_before_action :authenticate_user!

  steps :account_email, :subdomain_configuration, :language_selection, :currency_selection, :lms_type_selection

  def show
    @account = Account.find(session[:account_id])
    render_wizard
  end

  def update
    ActsAsTenant.without_tenant do
      @account = Account.find(session[:account_id])
      params[:account][:status] = step.to_s
      params[:account][:status] = 'created' if step == steps.last
      params[:account][:name] = params[:account][:subdomain] if params[:account][:subdomain].present?
      params[:account][:human_name] = params[:account][:subdomain] if params[:account][:subdomain].present?
      params[:account][:subdomain] = params[:account][:subdomain].parameterize if params[:account][:subdomain].present?

      if @account.update(account_params)
        notify_new_subscription_attempt if step == :subdomain_configuration
      else
        set_current_tenant_by_subdomain_and_domain # Ensure tenant is set for rerender
      end
      render_wizard @account, {}, { locale: I18n.locale }
    end
  end

  def notify_new_subscription_attempt
    # send an email to me
    AccountMailer.with(
      email: @account.email,
      human_name: @account.human_name,
      subdomain: @account.subdomain,
      lms_type: @account.lms_type
    ).new_subscription_attempt_email.deliver_later
  end

  def create
    @account = Account.create(status: 'pending', self_register: true, domain: ENV.fetch('APP_DOMAIN', nil))
    session[:account_id] = @account.id
    redirect_to wizard_path(steps.first)
  end

  def finish_wizard_path
    confirm_account_creation_path
  end

  def confirm_account_creation
    @account = Account.find(session[:account_id])
  end

  def deploy_self_registered_account
    @account = Account.find(session[:account_id])
    # binding.pry
    # if !verify_recaptcha(model: @account)
    #   flash[:alert] = "There was an error with the reCAPTCHA. Please try again."
    #   redirect_to confirm_account_creation_path
    # else
    deploy_account(@account)
    redirect_to self_register_thank_you_path
    # end
  end

  private

  def account_params
    params.require(:account).permit(:email, :subdomain, :lms_type, :status, :default_currency_code,
                                    :default_language_code, :name)
  end

  # Additional method to handle account dependencies creation
  def deploy_account(account)
    # Call to AccountCreationService to setup account dependencies
    # Ensure the service does not create a new account but instead uses the passed account
    ActsAsTenant.without_tenant do
      AccountCreationService.call(
        account:,
        subdomain: account.subdomain,
        # human_name: account.human_name,
        account_owner_email: account.email,
        default_language_code: account.default_language_code,
        default_currency_code: account.default_currency_code,
        lms_type: account.lms_type,
        enterprise_features: false
        # Add other parameters as required by your service
      )
    end
  end

  def set_progress
    @progress = if wizard_steps.any? && wizard_steps.index(step).present?
                  ((wizard_steps.index(step) + 1).to_d / wizard_steps.count.to_d) * 100
                else
                  0
                end
  end
end
