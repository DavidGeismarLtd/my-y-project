class Category < ApplicationRecord
  has_many :programs
  validates :name, :description, presence: true
  validates :name, uniqueness: true


  def label
    name
  end
end
