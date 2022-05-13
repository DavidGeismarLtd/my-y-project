module Organizations
  class RegisterCollaboratorsMailer < ApplicationMailer
    include MailerHelper
    def recap
      @collaborators_with_errors = params[:collaborators_with_errors]
      @organization_manager = params[:organization_manager]
      logger.info 'sending organization recap employees mailer...'
      mail(
        to: @organization_manager.email,
        subject: I18n.t('register_collaborators_mailer.subject')
      )
    end
  end
end
