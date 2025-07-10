# == Schema Information
#
# Table name: categories
#
#  id            :bigint           not null, primary key
#  display_image :boolean          default(FALSE), not null
#  identifier    :string           not null
#  lifecycle     :string           default(NULL)
#  lms_data      :jsonb            not null
#  lms_name      :string
#  lms_source    :string
#  slug          :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  account_id    :bigint           not null
#  lms_id        :string
#
# Indexes
#
#  index_categories_on_account_id                 (account_id)
#  index_categories_on_account_id_and_lms_id      (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_categories_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_categories_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Category < ApplicationRecord
  # INSERT_NEW_LMS_CATEGORY_CONCERN
  include IdentifierSupport
  include LifecycleSupport
  include Lms::Moodle::Category
  include Lms::RiseUp::Category
  extend FriendlyId
  include Tenantable
  translates :name, type: :string, ransack: false
  translates :description, type: :text, ransack: false
  has_one_attached :image, dependent: :detach
  has_many :categories_products, dependent: :destroy
  has_many :products, through: :categories_products
  # slug
  friendly_id :identifier, use: :scoped, scope: :account_id

  enum lms_source: { rise_up: 'rise_up', three_sixty_learning: 'three_sixty_learning', moodle: 'moodle' },
       _prefix: :lms_source

  validates :image, content_type: %i[png jpg jpeg], size: {
    less_than: 1.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }

  validates :lms_id, uniqueness: { scope: :account_id }, allow_blank: true

  # validates :name, length: { maximum: 40 }
  # validates :description, presence_in_all_locales: true,  length_in_all_locales: { maximum: 170 }
  validates :slug, uniqueness: { scope: :account_id }

  scope :in_published_products, lambda { |locale = I18n.locale|
    joins(:products)
      .where("products.publication_status -> :locale = 'true'::jsonb", locale:)
      .distinct
  }

  scope :in_catalog, lambda { |catalog|
    joins(products: :catalogs)
      .where(catalogs: { id: catalog.id })
      .distinct
  }

  after_save :reset_cache

  def maglev_label
    name
  end

  def maglev_image
    image.attached? ? Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true) : nil
  end

  def self.maglev_fetch_categories(site:, keyword:, max_items:)
    Mobility.with_locale(ActsAsTenant.current_tenant.default_language_code) do
      ActsAsTenant.current_tenant.categories.i18n do
        name.matches("%#{keyword}%")
      end.limit(max_items)
    end
  end

  private

  def reset_cache
    Rails.cache.delete_matched("*category_id/*#{id}*")
    Rails.cache.delete_matched("*category_id/*#{slug}*")
    Rails.cache.delete_matched("*category_ids/*#{id}*")
    Rails.cache.delete_matched("*category_ids/*#{slug}*")
    Rails.cache.delete_matched("*featured_category/#{id}*")
    Rails.cache.delete_matched("*featured_category/#{slug}*")
    Rails.cache.delete_matched("*categories/#{id}*")
    Rails.cache.delete_matched("*categories/#{slug}*")
    Rails.cache.delete_matched("*accounts/#{account_id}/*/categories")
    Rails.cache.delete_matched("#{account_id}/*filter_product/all")
  end
end
