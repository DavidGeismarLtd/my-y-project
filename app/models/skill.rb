# == Schema Information
#
# Table name: skills
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  lms_source :string
#  order      :integer
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_skills_on_account_id                 (account_id)
#  index_skills_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_skills_on_lms_data                   (lms_data) USING gin
#  index_skills_on_lms_id_and_account_id      (lms_id,account_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_skills_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Skill < ApplicationRecord
  include IdentifierSupport
  include LifecycleSupport
  include Tenantable
  extend FriendlyId
  # INSERT_NEW_LMS_SKILL_CONCERN
  include Lms::Moodle::Skill
  include Lms::RiseUp::Skill
  include Lms::ThreeSixtyLearning::Skill
  include SkillRepository
  # translations
  translates :yunoo_name, type: :string

  validates :lms_id, uniqueness: { scope: :account_id }, allow_blank: true
  validates :slug, uniqueness: { scope: :account_id }
  # associations
  has_many :products_skills, dependent: :destroy
  has_many :products, through: :products_skills
  has_many :learning_items_skills, dependent: :destroy
  has_one_attached :image, dependent: :detach
  # lms store accessors
  store_accessor :lms_data, :_id, :name, :author, :isMain
  # validations
  # TODO weird because yunoo_name is translated, maybe locally_validate ?
  # slug
  friendly_id :yunoo_name, use: :scoped, scope: :account_id
  # scopes
  default_scope { order(order: :asc) }

  enum lms_source: { rise_up: 'rise_up', three_sixty_learning: 'three_sixty_learning', moodle: 'moodle' },
       _prefix: :lms_source

  after_save :touch_products
  after_save :reset_cache

  private

  def touch_products
    products.update_all(updated_at: Time.now)
  end

  # TODO: add lms_name to skills
  def self.find_by_name(name)
    where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
  end

  def reset_cache
    Rails.cache.delete_matched("*skills/#{id}*")
    Rails.cache.delete_matched("*skills/#{slug}*")
    Rails.cache.delete_matched("*skill_id/*#{id}*")
    Rails.cache.delete_matched("*skill_ids/*#{id}*")
    Rails.cache.delete_matched("*skill_id/*#{slug}*")
    Rails.cache.delete_matched("*skill_ids/*#{slug}*")
    Rails.cache.delete_matched("*featured_skill/#{id}*")
    Rails.cache.delete_matched("*featured_skill/#{slug}*")
    Rails.cache.delete_matched("*accounts/#{account_id}/*/skills")
    Rails.cache.delete_matched("#{account_id}/*filter_product/all")
  end
end
