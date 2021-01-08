class Group < ApplicationRecord
  belongs_to :program, optional: true
  has_one :program
end
