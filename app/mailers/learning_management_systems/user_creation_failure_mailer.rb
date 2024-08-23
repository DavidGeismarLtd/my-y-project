module LearningManagementSystems
  class UserCreationFailureMailer < ApplicationMailer
    def recap
      @user = params[:user]
      @failure_reason = params[:failure_reason]
      @account = @user.account
      @account_owner = @account.account_owner
      @locale = @account.default_locale

      Mobility.with_locale(@account.default_language_code) do
        mail(
          from: 'noreply@yunoo.io',
          to: @account.email_delivery,
          subject: I18n.t(
            'mailers.user_creation_failure.subject',
            customer_email: @user.email,
            account_owner: @account.account_owner.email,
            account: @account,
            locale: @locale
          )
        )
      end
    end
  end
end
