class ApplicationMailer < ActionMailer::Base
  default from: 'no-reply@mail.yunoo.io'
  layout 'mailer'
  helper MailerHelper
end
