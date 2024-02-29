class DemoAccountMailer < ApplicationMailer
  def new_demo_account_attempt_creation
    @request_body = params[:request_body]

    mail(
      from: 'noreply@yunoo.io',
      to: 'davidgeismar@yunoo.io',
      subject: 'New demo attempt creation'
    )
  end

  def new_demo_account_creation_started
    @subdomain = params[:subdomain]
    mail(
      from: 'noreply@yunoo.io',
      to: 'davidgeismar@yunoo.io',
      subject: 'New demo attempt creation started'
    )
  end

  def new_demo_account_created
    @account = params[:account]

    mail(
      from: 'noreply@yunoo.io',
      to: @account.email,
      subject: 'Your Yunoo demo account is ready!'
    )
  end
end
