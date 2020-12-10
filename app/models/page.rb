class Page < ApplicationRecord
  has_many :editable_fields
  validates :name, uniqueness: true 
end
