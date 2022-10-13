class TicketMailer < ApplicationMailer
  include MailerHelper
  def summary
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      from: 'noreply@yunoo.io',
      to: account_recipient_email,
      subject: 'Vous avez reçu une nouvelle demande'
    )
  end
end
