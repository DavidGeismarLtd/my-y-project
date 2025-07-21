class AccountMailer < ApplicationMailer
  ACCOUNT_FROM_EMAIL = "noreply@riseupmonetisation.ai"    # Default from email for account-related communications
  CORE_ADMIN_EMAIL = "david.geismar@riseup.ai"

  def new_subscription_attempt_email
    @email = params[:email]
    @human_name = params[:human_name]
    @subdomain = params[:subdomain]
    @lms_type = params[:lms_type]
    mail(
      from: ACCOUNT_FROM_EMAIL,
      to: [CORE_ADMIN_EMAIL],
      subject: 'New subscription attempt'
    )
  end

  def self_registered_account_created
    @account = params[:account]
    mail(
      from: ACCOUNT_FROM_EMAIL,
      to: [CORE_ADMIN_EMAIL],
      subject: 'New self-registered account deployed'
    )
  end

  def failure_lms_account_sync
    @account = params[:account]
    @error = params[:error]
    mail(
      from: ACCOUNT_FROM_EMAIL,
      to: [@account.email, CORE_ADMIN_EMAIL],
      subject: I18n.t('account_mailer.failure_lms_account_sync.subject', account_name: @account.name, error: params[:error])
    )
  end

  def new_organization
    @organization_owner = params[:organization_owner]
    @account = params[:organization_owner].account
    mail(
      from: ACCOUNT_FROM_EMAIL,
      to: @account.email_delivery,
      subject: 'A new organization subscribed to your Yunoo website'
    )
  end

  def new_ticket
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      from: ACCOUNT_FROM_EMAIL,
      to: @account.email_delivery,
      subject: "You've received a new request"
    )
  end
end
