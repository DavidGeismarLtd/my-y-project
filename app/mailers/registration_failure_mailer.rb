class RegistrationFailureMailer < ApplicationMailer
  include MailerHelper
  def recap
    @registration = params[:registration]
    @failure_reason = params[:failure_reason]
    @account_owner = @registration.account.account_owner
    mail(
      from: 'noreply@yunoo.io',
      to: @account_owner.email,
      subject: I18n.t(
        'mailers.registration_failure.subject',
        customer_email: @registration.user.email,
        learning_item_title: @registration.learning_item.yunoo_title
      )
    )
  end
end
