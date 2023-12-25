class RegistrationMailer < ApplicationMailer
  include Rails.application.routes.url_helpers
  def notify_access_granted_to_yunoo_path
    @registration = params[:registration]
    @learning_item = @registration.learning_item
    @account = @learning_item.account
    @user = @registration.user
    mail(
      from: @account.account_mailer_from,
      to: @user.email,
      subject: I18n.t(
        'mailers.registration.notify_access_granted_to_yunoo_path.subject'
      )
    )
  end

  def notify_access_removed_from_yunoo_path
    @registration = params[:registration]
    @learning_item = @registration.learning_item
    @account = @learning_item.account
    @user = @registration.user
    mail(
      from: @account.account_mailer_from,
      to: @user.email,
      subject: I18n.t(
        'mailers.registration.notify_access_removed_from_yunoo_path.subject'
      )
    )
  end
end
