module MailerHelper
  CLOUDINARY_LOGO_URL = 'https://res.cloudinary.com/dockcyr0z/image/upload/v1619614019/25t4fafdpl5r4ikk6kdyybsi2pcz.png'.freeze
  MAILER_FROM = 'noreply@yunoo.io'.freeze

  def no_reply_email_sender_account(account)
    "<noreply@#{account.name}.io>"
  end

  def account_mailer_from(account)
    return "#{account.human_name} #{no_reply_email_sender_account(account)}" if account.human_name.present?

    MAILER_FROM
  end

  def account_recipient_email
    ActsAsTenant.current_tenant.email_recipient || ActsAsTenant.current_tenant.account_owner.email
  end
end
