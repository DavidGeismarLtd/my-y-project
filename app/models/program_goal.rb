class ProgramGoal < ApplicationRecord
  validates :description, presence: true
end
