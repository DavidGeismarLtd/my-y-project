module MailerHelper
  extend ActiveSupport::Concern
  def email_delivery
    return email_recipient if email_recipient.present?

    account_owner.email
  end

  def account_mailer_from
    "<noreply@#{full_domain}.io>"
  end
end
