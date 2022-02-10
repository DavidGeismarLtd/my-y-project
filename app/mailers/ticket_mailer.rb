class TicketMailer < ApplicationMailer
  include MailerHelper
  def summary
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      from: account_mailer_from(@account),
      to: @account.account_owner.email,
      subject: 'Vous avez reçu une nouvelle demande'
    )
  end
end
