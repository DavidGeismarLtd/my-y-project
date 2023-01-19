module MailerHelper
  MAILER_FROM = 'noreply@yunoo.io'.freeze

  def no_reply_email_sender_account(account)
    "<noreply@#{account.name}.io>"
  end

  def account_mailer_from(account)
    return "#{account.human_name} #{no_reply_email_sender_account(account)}" if account.human_name.present?

    MAILER_FROM
  end

  def account_recipient_email(_account = nil)
    return email_recipient if email_recipient.present?

    account_owner_email
  end

  def account_owner_email
    ActsAsTenant.current_tenant&.account_owner&.email
  end

  def email_recipient
    ActsAsTenant.current_tenant.email_recipient
  end
end
