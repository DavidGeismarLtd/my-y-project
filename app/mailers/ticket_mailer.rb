class TicketMailer < ApplicationMailer
  default from: 'contact@yunoo.io'

  def summary
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      to: @account.email_recipient,
      subject: 'Vous avez reçu une nouvelle demande'
    )
  end
end
