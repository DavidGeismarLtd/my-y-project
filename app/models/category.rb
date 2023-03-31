# == Schema Information
#
# Table name: categories
#
#  id         :bigint           not null, primary key
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_categories_on_account_id           (account_id)
#  index_categories_on_slug_and_account_id  (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Category < ApplicationRecord
  extend FriendlyId
  include Tenantable
  translates :name, type: :string, ransack: false
  translates :description, type: :text, ransack: false
  has_one_attached :image, dependent: :detach
  has_many :categories_products, dependent: :destroy
  has_many :products, through: :categories_products
  # slug
  friendly_id :name, use: :scoped, scope: :account_id
  validates :image, content_type: %i[png jpg jpeg], size: {
    less_than: 2.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }, aspect_ratio: :is_3_1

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
end
