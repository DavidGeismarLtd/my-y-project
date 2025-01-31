# frozen_string_literal: true

# == Schema Information
#
# Table name: authors
#
#  id           :bigint           not null, primary key
#  email        :string           not null
#  first_name   :string
#  last_name    :string
#  lifecycle    :string           default("live")
#  linkedin_url :string
#  lms_data     :jsonb
#  lms_name     :string
#  lms_source   :string
#  order        :integer
#  slug         :string
#  twitter_url  :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#  lms_id       :string
#
# Indexes
#
#  index_authors_on_account_id             (account_id)
#  index_authors_on_email_and_account_id   (email,account_id) UNIQUE
#  index_authors_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_authors_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Author < ApplicationRecord
  extend FriendlyId
  include Tenantable
  include LifecycleSupport
  # translations
  translates :bio, type: :text, ransack: false
  translates :headline, type: :string, ransack: false
  # associations
  has_one_attached :avatar, dependent: :detach
  has_many :authors_authorables, dependent: :destroy, class_name: 'AuthorsAuthorable'
  has_many :moodle_courses, through: :authors_authorables, source: :authorable, source_type: 'Moodle::Course'
  has_many :products
  has_many :paths, dependent: :nullify, class_name: 'ThreeSixtyLearning::Path'
  has_many :programs, class_name: ThreeSixtyLearning::Program.name, dependent: :nullify
  # validations
  validates :first_name, :last_name, :bio, :email, presence: true
  validates :email, uniqueness: { scope: :account_id }
  validates_length_of :headline, maximum: 30, allow_blank: true
  validates :lms_id, uniqueness: { scope: :account_id }, allow_nil: true
  validates :slug, uniqueness: { scope: :account_id }

  # validates :avatar, attached: true, content_type: %i[png jpg jpeg], size: {
  #   less_than: 1.megabytes,
  #   message: I18n.t('activerecord.errors.models.file_size_to_big')
  # }
  # scopes #
  scope :published_products_in_catalog, lambda { |catalog, locale = I18n.locale|
    joins(products: :catalogs_products)
      .where('products.publication_status ->> ? = ?', locale, 'true')
      .where(catalogs_products: { catalog_id: catalog.id })
      .distinct
  }

  scope :in_published_products_in_catalog, lambda { |catalog, locale = I18n.locale|
    joins(:products)
      .where('products.publication_status ->> ? = ?', locale, 'true')
      .where(products: { catalog_id: catalog.id })
      .distinct
  }
  # slug
  friendly_id :full_name, use: :scoped, scope: :account_id

  after_save :reset_product_cache
  before_destroy :nullify_products

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def reset_product_cache
    products.each do |product|
      product.save(validate: false)
    end
  end

  def nullify_products
    products.find_each do |product|
      product.author_id = nil
      product.save(validate: false)
    end
  end
end
