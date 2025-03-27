class OpportunityMailer < ApplicationMailer
  def new_opportunity_created
    @opportunity = params[:opportunity]
    @account = @opportunity.account
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.opportunity_mailer.new_opportunity_created.subject', account_name: @account.human_name
        )
      )
    end
  end
end
