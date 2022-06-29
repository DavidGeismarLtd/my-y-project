module Organizations
  class RegisterCollaboratorsMailer < ApplicationMailer
    include MailerHelper
    def recap
      @errors = params[:errors]
      @successes = params[:successes]
      @organization_owner = params[:organization_owner]
      logger.info 'sending organization recap employees mailer...'
      mail(
        to: @organization_owner.email,
        subject: I18n.t('register_collaborators_mailer.subject')
      )
    end
  end
end
