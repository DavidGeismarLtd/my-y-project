class Accounts::BuildController < ApplicationController
  include HubspotSupport
  layout 'registration/application'
  include Wicked::Wizard
  before_action :set_progress, only: [:show]
  skip_before_action :authenticate_user!

  steps :account_email, :subdomain_configuration, :language_selection, :currency_selection, :lms_type_selection,
        :recaptcha

  def show
    @account = Account.find(params[:account_id])
    @account.build_global_config unless @account.global_config
    render_wizard
  end

  def update
    ActsAsTenant.without_tenant do
      @account = Account.find(params[:account_id])
      params[:account][:status] = step.to_s
      params[:account][:status] = 'created' if step == steps.last
      params[:account][:name] = params[:account][:subdomain] if params[:account][:subdomain].present?
      # Add reCAPTCHA verification for the appropriate step
      if step == :recaptcha && !verify_recaptcha(model: @account)
        flash.now[:alert] = 'There was an error with the reCAPTCHA. Please try again.'
        render_wizard @account, {}, { locale: I18n.locale }
        return
      end

      if @account.update(account_params)
        if step == :subdomain_configuration
          # send an email to me
          AccountMailer.with(
            email: @account.email,
            human_name: @account.human_name,
            subdomain: @account.subdomain,
            lms_type: @account.lms_type
          ).new_subscription_attempt_email.deliver_later
        end
        if step == steps.last
          # Assuming all validations including reCAPTCHA passed and we're on the last step
          add_contact_to_hubspot_list('1', account_params[:email]) if Rails.env.production?

          create_account_dependencies(@account)
        end
        render_wizard @account, {}, { locale: I18n.locale }
      else
        set_current_tenant_by_subdomain_and_domain # Ensure tenant is set for rerender
        render_wizard @account
      end
    end
  end

  def create
    @account = Account.create(status: 'pending', self_register: true)
    redirect_to wizard_path(steps.first, account_id: @account.id)
  end

  def finish_wizard_path
    self_register_thank_you_path
  end

  private

  def account_params
    params.require(:account).permit(:email, :subdomain, :lms_type, :status, :default_currency_code,
                                    :default_language_code, :name)
  end

  # Additional method to handle account dependencies creation
  def create_account_dependencies(account)
    # Call to AccountCreationService to setup account dependencies
    # Ensure the service does not create a new account but instead uses the passed account
    AccountCreationService.call(
      account:,
      subdomain: account.subdomain,
      account_owner_email: account.email,
      default_language_code: account.default_language_code,
      default_currency_code: account.default_currency_code,
      lms_type: account.lms_type
      # Add other parameters as required by your service
    )
  end

  def set_progress
    @progress = if wizard_steps.any? && wizard_steps.index(step).present?
                  ((wizard_steps.index(step) + 1).to_d / wizard_steps.count.to_d) * 100
                else
                  0
                end
  end
end
