class ApplicationMailer < ActionMailer::Base
  default from: 'Yunoo <no-reply@mail.yunoo.io>',
          sender: 'mail.yunoo.io'
  layout 'mailer'
  helper MailerHelper
end
