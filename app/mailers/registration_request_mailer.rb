class RegistrationRequestMailer < ApplicationMailer
  def notify_account_owner
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @account_owner = @account.account_owner
    @locale = @account.default_locale
    mail(
      from: 'noreply@yunoo.io',
      to: @account.email_delivery,
      subject: I18n.t(
        'mailers.registration_request.notify_account_owner.subject'
      )
    )
  end

  def acknowledge_request
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @user = @registration_request.user
    mail(
      from: @account.account_mailer_from,
      to: @user.email,
      subject: I18n.t(
        'mailers.registration_request.acknowledge_request.subject'
      )
    )
  end
end
