# == Schema Information
#
# Table name: catalogs
#
#  id                           :bigint           not null, primary key
#  active_checkout_types_filter :boolean          default(TRUE)
#  active_fundings_filter       :boolean          default(FALSE)
#  active_languages_filter      :boolean          default(TRUE)
#  active_skills_filter         :boolean          default(TRUE)
#  description                  :text
#  is_default                   :boolean          default(FALSE), not null
#  name                         :string
#  slug                         :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  organization_id              :bigint
#
# Indexes
#
#  index_catalogs_on_account_id                 (account_id)
#  index_catalogs_on_account_id_and_is_default  (account_id,is_default) UNIQUE WHERE (is_default = true)
#  index_catalogs_on_organization_id            (organization_id)
#  index_catalogs_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#
class Catalog < ApplicationRecord
  include Tenantable
  extend FriendlyId
  has_many :catalogs_products, dependent: :destroy
  has_many :products, through: :catalogs_products
  has_many :skills, through: :products
  has_many :authors, through: :products
  has_many :categories, through: :products
  belongs_to :organization, optional: true

  friendly_id :name, use: :scoped, scope: :account_id

  validates :name, presence: true
  validates :slug, uniqueness: { scope: :account_id }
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
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end
end
