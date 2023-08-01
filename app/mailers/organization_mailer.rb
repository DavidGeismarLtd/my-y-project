class OrganizationMailer < ApplicationMailer
  def notify_organization_manager_revokation_done
    @organization = params[:organization]
    @organization_owner = @organization.organization_owner
    @revoked_registrations = params[:revoked_registrations]

    mail(
      from: 'noreply@yunoo.io',
      to: @organization_owner.email,
      subject: I18n.t('mailers.organization.notify_organization_manager_revokation_done.subject')
    )
  end
end
