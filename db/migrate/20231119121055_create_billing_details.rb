class CreateBillingDetails < ActiveRecord::Migration[7.0]
  include StripeSupport
  def change
    Customer.find_each do |customer|
      next if customer.billing_detail.present?
      account = customer.account
      customer.create_billing_detail!(
        account: account,
        name: customer.full_name,
        email: customer.email
      )
    en
#

    Organization.find_each do |organization|
      next if organization.billing_detail.present?
      organization_owner = organization.organization_owner
      account = organization.account
      email = if organization.email.present?
        organization.email
      elsif organization_owner&.email&.present?
        organization_owner.email
      else
        nil
      end
      organization.create_billing_detail!(
        account: account,
        name: organization.name,
        company_name: organization.name,
        email: email
      )
    end

  end
end
