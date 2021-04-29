module MailerHelper
  CLOUDINARY_LOGO_URL = 'https://res.cloudinary.com/dockcyr0z/image/upload/v1619614019/25t4fafdpl5r4ikk6kdyybsi2pcz.png'.freeze
  def account_logo(account)
    config = account.global_config
    url = if config.app_logo.attached?
            image_tag(config&.app_logo)
          else
            CLOUDINARY_LOGO_URL
          end
    content_tag(:img, src: url, height: '50px')
  end
end
