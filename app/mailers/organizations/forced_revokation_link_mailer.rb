module Organizations
  class ForcedRevokationLinkMailer < ApplicationMailer
    def alert
      @forced_revokation_link = params[:forced_revokation_link]
      mail(
        to: @forced_revokation_link.organization.organization_owner.email,
        subject: I18n.t('mailers.forced_revokation_link_mailer.alert.subject')
      )
    end
  end
end
