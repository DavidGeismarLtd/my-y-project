class CreateBillingDetails < ActiveRecord::Migration[7.0]
  include StripeSupport
  def change
    Customer.find_each do |customer|
      next if customer.billing_detail.present?
      account = customer.account
      # if customer.stripe_live_customer_id.present?
      #   stripe_customer = Stripe::Customer.retrieve(
      #     customer.stripe_live_customer_id,
      #     stripe_headers(account:, requested_mode: 'live')
      #   )
      #   binding.pry
      # elsif customer.stripe_test_customer_id.present?
      #   stripe_customer = Stripe::Customer.retrieve(
      #     customer.stripe_test_customer_id,
      #     stripe_headers(account:, requested_mode: 'test')
      #   )
      #   binding.pry
      # end
      customer.create_billing_detail!(
        account: account,
        name: customer.full_name,
        email: customer.email
      )
    end

    #  id                          :bigint           not null, primary key
#  city                        :string
#  company_name                :string
#  company_number              :string
#  country                     :string
#  current_increment           :integer          default(0)
#  email                       :string
#  invoice_prefix              :string
#  line_1                      :string
#  line_2                      :string
#  name                        :string
#  phone                       :string
#  postal_code                 :string
#  send_invoice_after_checkout :boolean          default(FALSE)
#  tax_number                  :string
#  created_at                  :datetime         not null
#  updated_at                  :datetime         not null
#  account_id                  :bigint           not null
#  organization_id             :bigint
#  user_id                     :bigint

#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE)
#  allow_quote_requests                   :boolean          default(FALSE)
#  collaborators_custom_fields            :jsonb
#  create_collaborator_on_lms_from_import :boolean          default(FALSE)
#  custom_fields                          :jsonb
#  email                                  :string
#  enable_collaborator_upload             :boolean          default(FALSE)
#  learners_count                         :string
#  lifecycle                              :string           default("live")
#  management_mode                        :string           default("buy")
#  message                                :text
#  name                                   :string
#  phone                                  :string
#  stripe_data                            :jsonb
#  tax_number                             :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint
#  organization_owner_id                  :bigint
#  stripe_live_customer_id                :string
#  stripe_test_customer_id                :string
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#

    Organization.find_each do |organization|
      next if organization.billing_detail.present?
      binding.pry
      organization_owner = organization.organization_owner
      account = organization.account
      # if organization_owner.stripe_live_customer_id.present?
      #   stripe_customer = Stripe::Customer.retrieve(
      #     organization_owner.stripe_live_customer_id,
      #     stripe_headers(account:, requested_mode: 'live')
      #   )
      #   binding.pry
      # elsif organization_owner.stripe_test_customer_id.present?
      #   stripe_customer = Stripe::Customer.retrieve(
      #     organization_owner.stripe_test_customer_id,
      #     stripe_headers(account:, requested_mode: 'test')
      #   )
      #   binding.pry
      # end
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
