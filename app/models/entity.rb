# == Schema Information
#
# Table name: entities
#
#  id                 :bigint           not null, primary key
#  color              :string
#  name               :string
#  position           :integer
#  slug               :string
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  rise_up_partner_id :bigint
#
# Indexes
#
#  index_entities_on_account_id          (account_id)
#  index_entities_on_rise_up_partner_id  (rise_up_partner_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_partner_id => rise_up_partners.id)
#
class Entity < ApplicationRecord
  HEX_COLOR_REGEX = /\A#(?:[0-9a-fA-F]{3}){1,2}\z/
  include Tenantable
  extend FriendlyId

  friendly_id :name, use: :scoped, scope: :account_id
  validates :slug, uniqueness: { scope: :account_id }
  validates :name, presence: true
  has_many :entities_products, dependent: :destroy
  has_many :products, through: :entities_products
  belongs_to :rise_up_partner, class_name: '::RiseUp::Partner', optional: true

  has_one_attached :logo
  has_one_attached :banner

  scope :ordered, -> {
    order(Arel.sql('CASE WHEN entities.position IS NULL THEN 1 ELSE 0 END, entities.position ASC'))
  }


  scope :with_published_products_in_catalog, lambda { |catalog, locale = I18n.locale|
    joins(products: :catalogs_products)
      .where('products.publication_status ->> ? = ?', locale, 'true')
      .where(catalogs_products: { catalog_id: catalog.id })
      .group('entities.id')
  }

  validates :color, presence: true, format: { with: HEX_COLOR_REGEX, message: "must be a valid hex color code" }


  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end
end
