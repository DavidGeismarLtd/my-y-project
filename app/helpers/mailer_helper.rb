module MailerHelper
  CLOUDINARY_LOGO_URL = 'https://res.cloudinary.com/dockcyr0z/image/upload/v1619614019/25t4fafdpl5r4ikk6kdyybsi2pcz.png'.freeze
  def account_logo(account)
    styles = account.app_style
    url = if styles&.app_logo&.attached?
            cloudinary_url(styles&.app_logo&.key, secure: true)
          else
            CLOUDINARY_LOGO_URL
          end
    image_tag(url, height: '50px')
  end
end
