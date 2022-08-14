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
class Skill < ApplicationRecord
  extend FriendlyId
  include Lms::Skill
  include SkillRepository
  translates :yunoo_name, type: :string, fallback_proc: proc { ActsAsTenant.current_tenant&.default_locale&.to_sym }
  acts_as_tenant(:account)
  attr_accessor :skip_yunoo_name_validation

  default_scope { order(order: :asc) }
  has_many :learning_items_skills, dependent: :destroy
  has_one_attached :image, dependent: :detach
  store_accessor :lms_data, :_id, :name, :author, :isMain
  validates_length_of :yunoo_name, maximum: 14, allow_blank: true, on: :update, unless: :skip_yunoo_name_validation
  validates :yunoo_name, uniqueness: { scope: :account_id }
  validates :lms_id, presence: true, uniqueness: { scope: :account_id }
  friendly_id :yunoo_name, use: :scoped, scope: :account_id
  scope :most_used_in_published_programs, lambda { |limit, tenant|
                                            where(
                                              id: most_used_in_published_programs_ids(limit, tenant)
                                            )
                                          }
  scope :visible, lambda { |tenant|
                    where(
                      id: visible_ids(tenant)
                    )
                  }

  def self.find_by_name(name)
    where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
  end

  def self.visible_ids(tenant)
    ActiveRecord::Base.connection.execute(
      "SELECT learning_items_skills.skill_id,
       count(*) FROM learning_items_skills INNER JOIN
       programs ON learning_items_skills.learning_item_id=programs.id AND learning_items_skills.learning_item_type='Program'
       WHERE programs.publication_status IN ( 'published') AND learning_items_skills.account_id = #{tenant.id} AND learning_items_skills.visible = 'true'
       GROUP BY skill_id ORDER BY count DESC".squish
    ).to_a.map { |record| record['skill_id'] }
  end

  def self.most_used_in_published_programs_ids(limit, tenant)
    ActiveRecord::Base.connection.execute(
      "SELECT programs_skills.skill_id,
       count(*) FROM programs_skills INNER JOIN
       programs ON programs_skills.program_id=programs.id
       WHERE programs.publication_status IN ( 'published') AND programs_skills.account_id = #{tenant.id} AND programs_skills.visible = 'true'
       GROUP BY skill_id ORDER BY count DESC".squish
    ).to_a.first(limit).map { |record| record['skill_id'] }
  end
end
