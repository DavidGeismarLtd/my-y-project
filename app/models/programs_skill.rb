class ProgramsSkill < ApplicationRecord
  acts_as_tenant(:account)

  belongs_to :skill
  belongs_to :program
  validates :skill_id, uniqueness: { scope: :program_id }
end
