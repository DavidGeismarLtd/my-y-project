# == Schema Information
#
# Table name: skills
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  order      :integer
#  slug       :string
#  yunoo_name :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_skills_on_account_id                 (account_id)
#  index_skills_on_lms_data                   (lms_data) USING gin
#  index_skills_on_lms_id_and_account_id      (lms_id,account_id) UNIQUE
#  index_skills_on_slug_and_account_id        (slug,account_id) UNIQUE
#  index_skills_on_yunoo_name_and_account_id  (yunoo_name,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
# == Schema Information
#
# Table name: skills
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  order      :integer
#  slug       :string
#  yunoo_name :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_skills_on_account_id                 (account_id)
#  index_skills_on_lms_data                   (lms_data) USING gin
#  index_skills_on_lms_id_and_account_id      (lms_id,account_id) UNIQUE
#  index_skills_on_slug_and_account_id        (slug,account_id) UNIQUE
#  index_skills_on_yunoo_name_and_account_id  (yunoo_name,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module ThreeSixtyLearning
  class Skill < ApplicationRecord
    extend FriendlyId
    include Lms::ThreeSixtyLearning::Skill
    include SkillRepository
    include Tenantable

    self.table_name = 'skills'

    # translations
    translates :yunoo_name, type: :string, fallback_proc: proc { ActsAsTenant.current_tenant&.default_locale&.to_sym }
    # custom acessor
    attr_accessor :skip_yunoo_name_validation

    # associations
    has_many :products_skills, dependent: :destroy
    has_many :products, through: :products_skills
    has_many :learning_items_skills, dependent: :destroy
    has_one_attached :image, dependent: :detach
    # lms store accessors
    store_accessor :lms_data, :_id, :name, :author, :isMain
    # validations
    validates_length_of :yunoo_name, maximum: 14, allow_blank: true, on: :update, unless: :skip_yunoo_name_validation
    validates :yunoo_name, uniqueness: { scope: :account_id }
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    # slug
    friendly_id :yunoo_name, use: :scoped, scope: :account_id
    # scopes
    default_scope { order(order: :asc) }

    after_save :touch_products

    private

    def touch_products
      products.update_all(updated_at: Time.now)
    end

    # TODO: add lms_name to skills
    def self.find_by_name(name)
      where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
    end
  end
end
