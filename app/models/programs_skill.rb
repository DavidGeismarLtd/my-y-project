# == Schema Information
#
# Table name: programs_skills
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  program_id :bigint           not null
#  skill_id   :bigint           not null
#
# Indexes
#
#  index_programs_skills_on_account_id  (account_id)
#  index_programs_skills_on_program_id  (program_id)
#  index_programs_skills_on_skill_id    (skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (program_id => programs.id)
#  fk_rails_...  (skill_id => skills.id)
#
class ProgramsSkill < ApplicationRecord
  acts_as_tenant(:account)

  belongs_to :skill
  belongs_to :program
  validates :skill_id, uniqueness: { scope: :program_id }
end
