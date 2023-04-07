# == Schema Information
#
# Table name: categories
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  lms_source :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_categories_on_account_id             (account_id)
#  index_categories_on_account_id_and_lms_id  (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_categories_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Category < ApplicationRecord
  include Lms::RiseUp::Category
  extend FriendlyId
  include Tenantable
  translates :name, type: :string, ransack: false
  translates :description, type: :text, ransack: false
  has_one_attached :image, dependent: :detach
  has_many :categories_products, dependent: :destroy
  has_many :products, through: :categories_products
  # slug
  friendly_id :name, use: :scoped, scope: :account_id

  enum lms_source: { rise_up: 'rise_up', three_sixty_learning: 'three_sixty_learning', moodle: 'moodle' },
       _prefix: :lms_source

  validates :image, content_type: %i[png jpg jpeg], size: {
    less_than: 2.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }, aspect_ratio: :is_3_1

  validates :lms_id, uniqueness: { scope: :account_id }, allow_blank: true

  localy_validates(
    :name,
    presence: true,
    length: { maximum: 40 }
  )

  localy_validates(
    :description,
    presence: true,
    length: { maximum: 170 }
  )

  scope :in_published_products, lambda { |locale = I18n.locale|
    joins(categories_products: { product: :string_translations })
      .where(
        string_translations: {
          translatable_type: 'Product',
          key: 'publication_status',
          value: 'published',
          locale:
        }
      ).uniq
  }

  after_save :reset_cache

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

  def self.find_by_lms_id_and_upsert(lms_id, attributes = {})
    category = find_by(
      lms_id:,
      account_id: attributes[:account_id]
    )
    unless category
      # we only update yunoo_name on create
      return new(attributes.merge(lms_id:)).save(validate: false)
    end

    category.assign_attributes(attributes.except(:name))
    category.save(validate: false)
  end
end
