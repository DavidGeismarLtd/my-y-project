class AccountNotificationsMailer < ApplicationMailer
  include MailerHelper
  def new_customer
    @customer = params[:customer]
    mail(
      from: 'noreply@yunoo.io',
      to: account_recipient_email,
      subject: 'A new customer subscribed to your Yunoo website'
    )
  end

  def new_organization
    @organization_owner = params[:organization_owner]
    mail(
      from: 'noreply@yunoo.io',
      to: account_recipient_email,
      subject: 'A new organization subscribed to your Yunoo website'
    )
  end

  def new_ticket
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      from: 'noreply@yunoo.io',
      to: account_recipient_email,
      subject: "You've received a new request"
    )
  end
end
