class OrganizationMailer < ApplicationMailer
  def organization_credit_created
    @organization = params[:organization]
    @organization_credit_count = params[:quantity] || 1
    @product_id = params[:product_id]
    @organization_owner = @organization.organization_owner
    @account = @organization.account

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @organization_owner.email,
        subject: I18n.t('mailers.organization.organization_credit_created.subject')
      )
    end
  end

  def notify_organization_manager_revocation_done
    @organization = params[:organization]
    @organization_owner = @organization.organization_owner
    @revoked_registrations = params[:revoked_registrations]
    @product = @revoked_registrations.first.product
    @account = @organization.account

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @organization_owner.email,
        subject: I18n.t('mailers.organization.notify_organization_manager_revocation_done.subject')
      )
    end
  end
end
