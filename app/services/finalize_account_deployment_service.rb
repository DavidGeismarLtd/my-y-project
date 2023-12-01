class FinalizeAccountDeploymentService < ApplicationService
  attr_accessor :account

  include Rails.application.routes.url_helpers

  def initialize(account)
    self.account = account
  end

  def call
    create_account_dependencies
  end

  private

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: account.email,
      account:
    )
    account_owner.save(validate: false)
    account.update!(account_owner_id: account_owner.id)
    account.create_global_config!(
      stripe_account:,
      stripe_account_link:,
      stripe_invoicing: true
    )
    account.create_app_style!
    account.create_billing_detail!
    account.create_shop!
    account.create_pages_and_fields
    account.account_owner.invite!
    account.update(status: 'deployed')
  end

  def stripe_account
    @stripe_account ||= Stripe::Account.create(
      type: 'standard',
      country: 'FR',
      email: account.email
    )
  end

  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: generate_stripe_account_link_url(
        protocol: 'https',
        stripe_account_id: stripe_account['id'],
        host: ENV.fetch('PLATFORM_ROOT_DOMAIN', nil)
      ),
      return_url: new_user_session_url(
        protocol: 'https',
        host: account.domain,
        subdomain: account.subdomain,
        from_redirection: 'stripe'
      ),
      type: 'account_onboarding'
    )
  end
end
