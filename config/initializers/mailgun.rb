if Rails.env.production?
  ActionMailer::Base.smtp_settings = {
    port: ENV.fetch('MAILGUN_SMTP_PORT'),
    address: ENV.fetch('MAILGUN_SMTP_SERVER'),
    user_name: ENV.fetch('MAILGUN_SMTP_LOGIN'),
    password: ENV.fetch('MAILGUN_SMTP_PASSWORD'),
    domain: 'yourapp.heroku.com',
    authentication: :plain
  }
  ActionMailer::Base.delivery_method = :smtp
  ActionMailer::Base.perform_deliveries = ENV['SEND_EMAIL'] == 'true'
end
