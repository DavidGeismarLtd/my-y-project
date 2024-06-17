class RegistrationFailureMailer < ApplicationMailer
  def recap
    @registration = params[:registration]
    @failure_reason = params[:failure_reason]
    @account = @registration.account
    @account_owner = @account.account_owner
    @locale = @account.default_locale

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.registration_failure.subject',
          customer_email: @registration.user.email,
          learning_item_title: @registration.learning_item.lms_name,
          locale: @locale
        )
      )
    end
  end
end
