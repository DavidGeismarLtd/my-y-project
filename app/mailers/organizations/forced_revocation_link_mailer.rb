module Organizations
  class ForcedRevocationLinkMailer < ApplicationMailer
    def alert
      @forced_revocation_link = params[:forced_revocation_link]
      mail(
        to: @forced_revocation_link.organization.organization_owner.email,
        subject: I18n.t('mailers.forced_revocation_link_mailer.alert.subject')
      )
    end
  end
end
