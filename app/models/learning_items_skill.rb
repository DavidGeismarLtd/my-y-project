# == Schema Information
#
# Table name: learning_items_skills
#
#  id                 :bigint           not null, primary key
#  learning_item_type :string
#  visible            :boolean          default(FALSE)
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  learning_item_id   :bigint
#  program_id         :bigint           not null
#  skill_id           :bigint           not null
#
# Indexes
#
#  index_learning_items_skills_on_account_id  (account_id)
#  index_learning_items_skills_on_program_id  (program_id)
#  index_learning_items_skills_on_skill_id    (skill_id)
#  index_programs_skills_on_learning_item     (learning_item_type,learning_item_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => programs.id)
#  fk_rails_...  (skill_id => skills.id)
#
class LearningItemsSkill < ApplicationRecord
  include Learnable
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :skill
  validates :skill_id, uniqueness: { scope: %i[learning_item_id learning_item_type] }
  validate :max_visible_skills_per_programs
  scope :visible, -> { includes(:skill).where(visible: true) }

  def max_visible_skills_per_programs
    if visible && learning_item.visible_learning_items_skills.count >= 2
      errors.add(
        :too_many_visible_skills,
        I18n.t(
          'activerecord.errors.models.programs_skill.too_many_visible_skills'
        )
      )
    end
  end
end
