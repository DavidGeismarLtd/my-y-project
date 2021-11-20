class ApplicationMailer < ActionMailer::Base
  default from: 'no-reply@yunoo.io'
  layout 'mailer'
  helper MailerHelper
end
