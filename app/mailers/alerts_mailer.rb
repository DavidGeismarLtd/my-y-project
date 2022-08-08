class AlertsMailer < ApplicationMailer
  include MailerHelper

  def product_linked_to_passed_session
    @account_owner = params[:account_owner]
    @product = params[:product]
    mail(
      from: 'noreply@yunoo.io',
      to: @account_owner.email,
      subject: I18n.t(
        'mailers.alerts_mailer.product_linked_to_passed_session.subject',
        product_title: @product.yunoo_title
      )
    )
  end
end
