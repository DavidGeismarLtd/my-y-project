class Registration < ApplicationRecord
  belongs_to :user
  belongs_to :program

  validates :user, :program, presence: true
end
