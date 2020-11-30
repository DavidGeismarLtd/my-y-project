class ProgramPreRequisite < ApplicationRecord
  belongs_to :program
  validates :description, presence: true
end
