class RegistrationRequestMailer < ApplicationMailer
  def request_created_notify_admin
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @account_owner = @account.account_owner
    @locale = @account.default_locale

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.registration_request_mailer.request_created_notify_admin.subject'
        )
      )
    end
  end

  def request_created_notify_requester
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @locale = @account.default_locale

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @registration_request.user.email,
        subject: I18n.t(
          'mailers.registration_request_mailer.request_created_notify_requester.subject'
        )
      )
    end
  end


  def request_approved_subject_to_payment
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @user = @registration_request.user

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @user.email,
        subject: I18n.t(
          'mailers.registration_request_mailer.request_approved_subject_to_payment.subject'
        )
      )
    end
  end

  def request_rejected
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @user = @registration_request.user

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @user.email,
        subject: I18n.t(
          'mailers.registration_request_mailer.request_rejected.subject'
        )
      )
    end
  end

  def request_approved
    @registration_request = params[:registration_request]
    @account = @registration_request.account
    @user = @registration_request.user

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @user.email,
        subject: I18n.t(
          'mailers.registration_request_mailer.request_approved.subject'
        )
      )
    end
  end
end
