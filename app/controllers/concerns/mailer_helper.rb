module MailerHelper
  extend ActiveSupport::Concern
  MAILER_FROM = 'noreply@yunoo.io'.freeze

  def no_reply_email_sender_account
    "<noreply@#{name}.io>"
  end

  def email_delivery
    return email_recipient if email_recipient.present?

    account_owner.email
  end

  def account_mailer_from
    return "#{human_name} #{no_reply_email_sender_account}" if human_name.present?

    MAILER_FROM
  end
end
