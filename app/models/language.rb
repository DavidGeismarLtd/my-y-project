class Language < ApplicationRecord
  has_many :programs, through: :languages_programs
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
end
