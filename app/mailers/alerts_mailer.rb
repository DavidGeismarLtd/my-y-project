class AlertsMailer < ApplicationMailer
  def product_linked_to_passed_session
    @account_owner = params[:account_owner]
    @product = params[:product]
    @account = @account_owner.account
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.alerts_mailer.product_linked_to_passed_session.subject',
          product_title: @product.yunoo_title
        )
      )
    end
  end
end
