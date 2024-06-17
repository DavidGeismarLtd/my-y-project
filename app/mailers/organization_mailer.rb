class OrganizationMailer < ApplicationMailer
  def notify_organization_manager_revocation_done
    @organization = params[:organization]
    @organization_owner = @organization.organization_owner
    @revoked_registrations = params[:revoked_registrations]
    @product = @revoked_registrations.first.product
    @account = @organization.account

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @organization_owner.email,
        subject: I18n.t('mailers.organization.notify_organization_manager_revocation_done.subject')
      )
    end
  end
end
