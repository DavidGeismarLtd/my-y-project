class ProductLinkedToPassedSessionAlertMailer < ApplicationMailer
  include MailerHelper
  def recap
    @account_owner = params[:account_owner]
    @product = params[:product]
    @session = params[:session]
    mail(
      from: 'noreply@yunoo.io',
      to: @account_owner_email,
      subject: I18n.t(
        'mailers.product_linked_to_passed_session_alert_mailer.subject',
        product_title: @product.yunoo_title,
        session: @session.yunoo_title
      )
    )
  end
end
