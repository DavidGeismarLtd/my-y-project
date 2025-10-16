# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  access_control_list          :jsonb
#  email                        :string           default("")
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  lms_creation_status          :string
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  lms_suspension_date          :datetime
#  onboarding_tour_completed    :boolean          default(FALSE), not null
#  onboarding_tour_current_step :integer          default(0)
#  preferred_language           :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  stripe_data                  :jsonb
#  tax_number                   :string
#  title                        :string
#  type                         :string           default("Customer")
#  uid                          :string
#  username                     :string           not null
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  invited_by_id                :bigint
#  lms_id                       :string
#  organization_id              :bigint
#  paystack_live_customer_id    :string
#  paystack_test_customer_id    :string
#  stripe_live_customer_id      :string
#  stripe_test_customer_id      :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_lms_id_and_account_id              (lms_id,account_id) UNIQUE
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#  index_users_on_username_and_account_id            (username,account_id) UNIQUE
#  uniq_non_collab_email_per_account                 (lower((email)::text), account_id) UNIQUE WHERE (((type)::text <> 'Collaborator'::text) AND (email IS NOT NULL) AND ((email)::text <> ''::text))
#
class Customer < User
  include Customers::CustomActionsCallbacks
  include BillableSupport
  attr_accessor :skip_admin_notification

  after_commit :notify_admin
  after_create :set_billing_detail
  # associations
  has_many :tickets, dependent: :nullify, foreign_key: 'user_id'
  has_many :payment_transactions, dependent: :nullify, foreign_key: 'user_id'
  has_many :invoices, dependent: :destroy, foreign_key: 'user_id'

  def registration_for_product(product)
    registrations.where(
      product_id: product.id
    ).first
  end

  def registration_granted_for_product(product)
    registrations.where(
      product_id: product.id,
      access_status: 'granted'
    ).first
  end

  def lms_email_alias
    alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end

  def notify_admin
    return if skip_admin_notification

    AccountNotificationsMailer.with(
      customer: self
    ).new_customer.deliver_later
  end

  def set_billing_detail
    return if billing_detail.present?

    BillingDetail.create!(
      billable: self,
      account:,
      email:,
      first_name:,
      last_name:,
      name: full_name
    )
    reload if Rails.env.test?
  end

  def find_or_create_on_lms
    ::LearningManagementSystems::FindOrCreateUserService.call(user: self, locale: account.default_locale)
  end
end
