class Argument < ApplicationRecord
  belongs_to :program

  validates :description, :icon, presence: true

  enumerize :icon, in: [:clock, :female]
end
