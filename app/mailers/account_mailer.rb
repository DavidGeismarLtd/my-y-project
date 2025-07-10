class AccountMailer < ApplicationMailer
  def new_subscription_attempt_email
    @email = params[:email]
    @human_name = params[:human_name]
    @subdomain = params[:subdomain]
    @lms_type = params[:lms_type]
    mail(
      from: 'noreply@yunoo.io',
      to: ['davidgeismar@yunoo.io', 'kevin@yunoo.io'],
      subject: 'New subscription attempt'
    )
  end

  def self_registered_account_created
    @account = params[:account]
    mail(
      from: 'noreply@yunoo.io',
      to: ['davidgeismar@yunoo.io', 'kevin@yunoo.io'],
      subject: 'New self-registered account deployed'
    )
  end

  def new_organization
    @organization_owner = params[:organization_owner]
    @account = params[:organization_owner].account
    mail(
      from: 'noreply@yunoo.io',
      to: @account.email_delivery,
      subject: 'A new organization subscribed to your Yunoo website'
    )
  end

  def new_ticket
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      from: 'noreply@yunoo.io',
      to: @account.email_delivery,
      subject: "You've received a new request"
    )
  end
end
