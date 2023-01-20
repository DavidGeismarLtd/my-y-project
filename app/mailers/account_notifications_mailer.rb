class AccountNotificationsMailer < ApplicationMailer
  def new_customer
    @customer = params[:customer]
    @account = @customer.account
    mail(
      from: 'noreply@yunoo.io',
      to: @account.email_delivery,
      subject: 'A new customer subscribed to your Yunoo website'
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
