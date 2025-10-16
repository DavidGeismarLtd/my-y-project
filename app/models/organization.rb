# == Schema Information
#
# Table name: organizations
#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE), not null
#  allow_quote_requests                   :boolean          default(FALSE), not null
#  create_collaborator_on_lms_from_import :boolean          default(FALSE), not null
#  email                                  :string
#  enable_collaborator_upload             :boolean          default(FALSE), not null
#  learners_count                         :string
#  lifecycle                              :string           default("live")
#  management_mode                        :string           default("buy")
#  message                                :text
#  multilingual                           :boolean          default(FALSE)
#  name                                   :string           not null
#  phone                                  :string
#  stripe_data                            :jsonb
#  tax_number                             :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint           not null
#  catalog_id                             :bigint
#  paystack_live_customer_id              :string
#  paystack_test_customer_id              :string
#  stripe_live_customer_id                :string
#  stripe_test_customer_id                :string
#
# Indexes
#
#  index_organizations_on_account_id  (account_id)
#  index_organizations_on_catalog_id  (catalog_id)
#
# Foreign Keys
#
#  fk_rails_...  (catalog_id => catalogs.id) ON DELETE => nullify
#

# problem of collaborators when archiving an organization
# we dont set_billing_detail like we do in customer
# because it is done in the organization form
# we should probably rethink this
class Organization < ApplicationRecord
  include Organizations::CustomActionsCallbacks
  include CustomFieldSupport
  include Tenantable
  include LifecycleSupport
  include AssociatedGroupsSupport
  include BillableSupport
  before_validation do
    set_catalog if catalog_id.nil?
  end
  validates :name, presence: true, uniqueness: { scope: :account_id }
  # this leads to an error on update
  # dont know why
  # we dont need a validation on email
  # validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, on: :update
  validate :enable_buy_budget_if_budget_mode
  has_one_attached :logo, dependent: :detach
  has_one :organization_owner, class_name: 'OrganizationOwner', dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :organizations_users, dependent: :destroy
  has_many :payment_transactions, dependent: :nullify
  has_many :invoices, dependent: :destroy, as: :billable
  has_many :quotes, dependent: :destroy, as: :billable
  has_many :registrations, dependent: :nullify
  has_many :import_jobs, dependent: :destroy
  has_many :users, through: :organizations_users
  belongs_to :catalog, optional: true
  has_many :used_credits, -> { where(status: 'used') }, class_name: 'OrganizationCredit'
  has_many :valid_credits, -> { where(status: 'valid') }, class_name: 'OrganizationCredit'
  has_many :valid_universal_credits, -> { where(status: 'valid', kind: 'universal') }, class_name: 'OrganizationCredit'
  has_many :collaborators, lambda {
                             where(type: 'Collaborator')
                           }, class_name: 'Collaborator', through: :organizations_users, source: :user
  has_many :training_budget_transactions
  has_one :billing_detail, dependent: :destroy, as: :billable
  belongs_to :catalog
  accepts_nested_attributes_for :organization_owner
  enum management_mode: { budget: 'budget', buy: 'buy' }, _prefix: :management_mode
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }
  present_select_options(:management_modes)

  # enrollment_object can be a product or a learning_item (group, session)
  def collaborators_without_registration_to_learning_item(enrollment_object)
    if enrollment_object.is_a?(Product)
      collaborators.left_joins(:registrations)
        .where.not(
          registrations: {
            product_id: enrollment_object.id,
          }
        )
    else
      collaborators.left_joins(:registrations)
                  .where.not(
                    registrations: {
                      learning_item_id: learning_item.id,
                      learning_item_type: learning_item.class.to_s
                    }
                  )
    end
  end

  def full_name
    name
  end

  def products
    catalog.products
  end

  def collaborators_count
    collaborators.count
  end

  def collaborator_registrations_for(enrollment_object)
    if enrollment_object.is_a?(Product)
      registrations.where(
        product_id: enrollment_object.id
      )
    else
      registrations.where(
        learning_item: enrollment_object
      )
    end
  end

  def grouped_organization_credits
    organization_credits.group(:product).count
  end

  def valid_grouped_organization_credits
    valid_credits.group(:product).count
  end

  def used_grouped_organization_credits
    used_credits.group(:product).count
  end

  def has_universal_or_specific_credits_for_product?(product)
    valid_credits.where(product: product).present? || valid_universal_credits.present?
  end

  def valid_credits_for(product)
    valid_credits.where(product:)
  end

  def training_budget_total_cents
    @training_budget_total_cents ||= training_budget_transactions.sum(:total_cents)
  end

  def can_spend_on_product(product, valid_credit_for_product_count = nil)
    return true if product.acquisition_mode_free?

    if management_mode_buy?
      return true if valid_universal_credits.present?

      valid_credit_for_product_count ||= valid_credits_for(product).count
      return valid_credit_for_product_count.positive?
    end
    return training_budget_total_cents >= product.default_price_without_tax_cents if management_mode_budget?

    raise 'unidentified management mode for organization'
  end

  def training_budget_total
    @training_budget_total ||= training_budget_total_cents / 100.0
  end

  def organization_owner_first_name
    organization_owner&.first_name
  end

  def organization_owner_last_name
    organization_owner&.last_name
  end

  def organization_owner_email
    organization_owner&.email
  end

  def enable_buy_budget_if_budget_mode
    return unless allow_buy_budget && management_mode_buy?

    errors.add(
      :allow_buy_budget,
      'You can only allow organization to buy budget if you are in "budget" management mode'
    )
  end

  def set_catalog
    self.catalog = Catalog.find_by(account_id:, is_default: true)
  end
end
