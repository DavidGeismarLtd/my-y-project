module MailerHelper
  CLOUDINARY_LOGO_URL = 'https://res.cloudinary.com/dockcyr0z/image/upload/v1619614019/25t4fafdpl5r4ikk6kdyybsi2pcz.png'.freeze
  def account_logo(resource)
    styles = resource.account.app_style
    url = if styles&.app_logo&.attached?
            cloudinary_url(styles&.app_logo&.key, secure: true)
          else
            CLOUDINARY_LOGO_URL
          end
    url = CLOUDINARY_LOGO_URL if account_owner(resource)

    image_tag(url, height: '50px')
  end

  def signature(resource)
    account_name = resource.account.name.capitalize if resource.account
    account_name = 'Yunoo' if account_owner(resource)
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

  def account_owner(resource)
    resource.is_a?(Administrator) && resource.ownable_account
  end
end
