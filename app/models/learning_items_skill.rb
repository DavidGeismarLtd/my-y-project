# == Schema Information
#
# Table name: learning_items_skills
#
#  id                 :bigint           not null, primary key
#  learning_item_type :string
#  visible            :boolean          default(TRUE), not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  learning_item_id   :bigint
#  skill_id           :bigint           not null
#
# Indexes
#
#  index_learning_items_skills_on_account_id             (account_id)
#  index_learning_items_skills_on_skill_id               (skill_id)
#  index_learning_items_skills_on_skill_id_item_id_type  (skill_id,learning_item_id,learning_item_type) UNIQUE
#  index_programs_skills_on_learning_item                (learning_item_type,learning_item_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (skill_id => skills.id)
#
class LearningItemsSkill < ApplicationRecord
  include Learnable
  include Tenantable
  # associations
  belongs_to :skill, class_name: Skill.name
  # validations
  validates :skill_id, uniqueness: { scope: %i[learning_item_id learning_item_type] }
end
