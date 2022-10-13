# == Schema Information
#
# Table name: organizations
#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE)
#  catalog_mode                           :string           default("default")
#  create_collaborator_on_lms_from_import :boolean          default(FALSE)
#  enable_collaborator_upload             :boolean          default(FALSE)
#  learners_count                         :string
#  management_mode                        :string           default("buy")
#  message                                :text
#  name                                   :string
#  phone                                  :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint
#  organization_owner_id                  :bigint
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
class Organization < ApplicationRecord
  validates_uniqueness_of :name, allow_blank: false
  validate :enable_buy_budget_if_budget_mode
  belongs_to :organization_owner, foreign_key: :organization_owner_id, class_name: 'OrganizationOwner',
                                  optional: true
  has_many :organization_managers
  has_many :organization_credits
  has_many :organizations_users
  has_many :payment_transactions
  has_many :registrations
  has_many :import_jobs
  has_many :users, through: :organizations_users
  has_many :valid_credits, -> { where(status: 'valid') }, class_name: 'OrganizationCredit'
  has_many :collaborators, lambda {
                             where(type: 'Collaborator')
                           }, class_name: 'Collaborator', through: :organizations_users, source: :user
  has_many :training_budget_transactions
  has_many :group_items, as: :item, dependent: :destroy
  has_many :groups, through: :group_items
  accepts_nested_attributes_for :organization_owner
  belongs_to :account
  acts_as_tenant(:account)
  enum management_mode: { budget: 'budget', buy: 'buy' }, _prefix: :management_mode
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }

  def collaborators_without_registration_to_learning_item(learning_item)
    collaborators.left_joins(:registrations)
                 .where.not(
                   registrations: {
                     learning_item_id: learning_item.id,
                     learning_item_type: learning_item.class.to_s
                   }
                 )
  end

  def collaborators_count
    collaborators.count
  end

  def collaborator_registrations_for(learning_item)
    registrations.where(
      learning_item: learning_item
    )
  end

  def grouped_organization_credits
    organization_credits.group(:product).count
  end

  def valid_credits_for(product)
    valid_credits.where(product: product)
  end

  def training_budget_total_cents
    @training_budget_total_cents ||= training_budget_transactions.sum(:total_cents)
  end

  def can_spend_on_product(product, valid_credit_for_product_count = nil)
    return true if product.stripe_checkout_mode_free?

    if management_mode_buy?
      valid_credit_for_product_count ||= valid_credits_for(product).count
      return valid_credit_for_product_count.positive?
    end
    return training_budget_total_cents >= product.price_cents if management_mode_budget?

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

  def self.present_management_modes
    management_modes.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.organization.management_modes.#{k}"
      end
    end
  end

  def enable_buy_budget_if_budget_mode
    if allow_buy_budget && management_mode_buy?
      errors.add(
        :allow_buy_budget,
        'You can only allow organization to buy budget if you are in "budget" management mode'
      )
    end
  end

  # def organization_accesses
  #   ActiveRecord::Associations::CollectionProxy.new(
  #     klass: OrganizationAccess,
  #       organization_credits.group(:product_id, :status).count.map do |product_id_status, count|
  #         product_id, status = *product_id_status
  #         OrganizationAccess.new(
  #           organization: self,
  #           product: Product.find(product_id),
  #           status: status,
  #           count: count
  #         )
  #     end
  #   )
  # end
end
