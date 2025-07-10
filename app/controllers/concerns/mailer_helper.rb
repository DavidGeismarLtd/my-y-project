module MailerHelper
  extend ActiveSupport::Concern
  def email_delivery
    list = email_recipients_list.presence || [account_owner.email]
    list.first(3)
  end

  def account_mailer_from
    "<noreply@#{full_domain}.io>"
  end
end
