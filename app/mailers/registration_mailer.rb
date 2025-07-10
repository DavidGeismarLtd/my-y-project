class RegistrationMailer < ApplicationMailer
  include Rails.application.routes.url_helpers
  def notify_access_granted_to_yunoo_path
    @registration = params[:registration]
    @learning_item = @registration.learning_item
    @account = @learning_item.account
    @user = @registration.user

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @user.email,
        subject: I18n.t(
          'mailers.registration.notify_access_granted_to_yunoo_path.subject'
        )
      )
    end
  end

  def notify_access_removed_from_yunoo_path
    @registration = params[:registration]
    @learning_item = @registration.learning_item
    @account = @learning_item.account
    @user = @registration.user

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @user.email,
        subject: I18n.t(
          'mailers.registration.notify_access_removed_from_yunoo_path.subject'
        )
      )
    end
  end
end
