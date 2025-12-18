# == Schema Information
#
# Table name: catalogs
#
#  id                           :bigint           not null, primary key
#  access_type                  :string           default("public"), not null
#  active_checkout_types_filter :boolean          default(TRUE)
#  active_fundings_filter       :boolean          default(FALSE)
#  active_languages_filter      :boolean          default(TRUE)
#  active_skills_filter         :boolean          default(TRUE)
#  allow_user_signin            :boolean          default(TRUE), not null
#  allow_user_signup            :boolean          default(TRUE), not null
#  description                  :text
#  is_default                   :boolean          default(FALSE), not null
#  name                         :string
#  public                       :boolean          default(TRUE)
#  slug                         :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#
# Indexes
#
#  index_catalogs_on_account_id                 (account_id)
#  index_catalogs_on_account_id_and_is_default  (account_id,is_default) UNIQUE WHERE (is_default = true)
#  index_catalogs_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Catalog < ApplicationRecord
  include Tenantable
  extend FriendlyId
  has_many :catalogs_products, dependent: :destroy
  has_many :products, through: :catalogs_products
  has_many :skills, through: :products
  has_many :authors, through: :products
  has_many :categories, through: :products
  has_one :organization, dependent: :nullify

  friendly_id :name, use: :scoped, scope: :account_id

  validates :name, presence: true
  validates :slug, uniqueness: { scope: :account_id }

  translates :title, :subtitle, type: :text
  # Add uniqueness validation for is_default within the scope of account_id
  validate :only_one_default_per_account

  after_commit :reset_cache

  enum access_type: {
    public: 'public',
    private: 'private'
  }, _prefix: :access_type

  present_select_options(:access_type)
  # validation for is default scope account_id
  # def should_render_filters?
  #   @should_render_filters ||= filters_present? || params[:display_filters]
  # end

  # def filters_present?
  #   (active_skills_filter && skills.present?) ||
  #     (active_languages_filter && languages.count > 1) ||
  #     active_checkout_types_filter ||
  #     active_fundings_filter
  # end

  def signin_enabled?
    allow_user_signin
  end

  def signup_enabled?
    allow_user_signup
  end

  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end

  def public_url
    return nil unless slug.present?

    Rails.application.routes.url_helpers.catalog_url(
      I18n.locale,
      self.slug,
      host: account.domain,
      subdomain: account.subdomain,
      protocol: Rails.env.production? ? 'https' : 'http',
      port: Rails.env.production? ? nil : 3000
    )
  end

  private

  def reset_cache
    Rails.logger.debug "Resetting cache for catalog #{id}"
    Rails.cache.delete_matched("views/catalogs/#{id}-*")
    Rails.cache.delete_matched("*catalogs/#{id}*")
  end

  def only_one_default_per_account
    # necessary for tests
    # current_account = Account.find(account_id)
    return unless is_default && account.catalogs.where(is_default: true).where.not(id:).exists?

    errors.add(:is_default, 'can only have one default per account')
  end
end
