class RegistrationFailureMailer < ApplicationMailer
  include MailerHelper
  def recap
    @registration = params[:registration]
    @failure_reason = params[:failure_reason]
    @account = @registration.account
    @account_owner = @account.account_owner
    @locale = @account.default_locale
    mail(
      from: 'noreply@yunoo.io',
      to: account_recipient_email,
      subject: I18n.t(
        'mailers.registration_failure.subject',
        customer_email: @registration.user.email,
        learning_item_title: @registration.learning_item.yunoo_title,
        locale: @locale
      )
    )
  end
end
