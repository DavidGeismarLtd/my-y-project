class DemoAccountMailer < ApplicationMailer
  def new_demo_account_created
    @request = params[:request]
    @params = params[:request_params]

    mail(
      from: 'noreply@yunoo.io',
      to: 'davidgeismar@yunoo.io',
      subject: 'New demo account created'
    )
  end
end
