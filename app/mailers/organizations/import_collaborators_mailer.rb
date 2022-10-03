module Organizations
  class ImportCollaboratorsMailer < ApplicationMailer
    include MailerHelper
    def errors
      @errors = params[:errors]
      @organization_owner = params[:organization_owner]
      mail(
        to: @organization_owner.email,
        subject: I18n.t('import_collaborators_mailer.errors.subject')
      )
    end
  end
end
