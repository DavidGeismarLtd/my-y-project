class RegistrationFailureMailer < ApplicationMailer
  include MailerHelper
  def recap
    @registration = params[:registration]
    @failure_reason = params[:failure_reason]
    @account = params[:account]
    @account_owner_email = @account.account_owner.email
    mail(
      from: 'noreply@yunoo.io',
      to: @account_owner_email,
      subject: I18n.t('mailers.registration_failure.subject', product_title: @registration.product.yunoo_title,
                                                              account_name: @invoice.account.human_name)
    )
  end
end
