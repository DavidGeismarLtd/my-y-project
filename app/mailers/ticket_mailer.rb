class TicketMailer < ApplicationMailer
  def summary
    @ticket = params[:ticket]
    @account = @ticket.account
    mail(
      to: @account.account_owner.email,
      subject: 'Vous avez reçu une nouvelle demande'
    )
  end
end
