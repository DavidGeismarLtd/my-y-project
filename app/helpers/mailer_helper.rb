module MailerHelper
  CLOUDINARY_LOGO_URL = 'https://res.cloudinary.com/dockcyr0z/image/upload/v1619614019/25t4fafdpl5r4ikk6kdyybsi2pcz.png'.freeze
  MAILER_FROM = 'noreply@yunoo.io'.freeze

  def account_logo(resource)
    styles = resource.account.app_style
    url = if styles&.app_logo&.attached?
            cloudinary_url(styles&.app_logo&.key, secure: true)
          else
            CLOUDINARY_LOGO_URL
          end
    url = CLOUDINARY_LOGO_URL if !resource.is_a?(Ticket) && resource.account_owner?
    image_tag(url, height: '50px')
  end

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

  def signature(resource)
    account_name = resource.account.human_name if resource.account
    account_name = 'Yunoo' if !resource.is_a?(Ticket) && resource.account_owner?
    content_tag :div do
      content_tag(:p,
                  I18n.t(
                    'mailers.team_with_name',
                    account_name: account_name
                  )) +
        content_tag(:p, I18n.t('mailers.thank_you')) +
        account_logo(resource)
    end
  end
end
