class Category < ApplicationRecord
  has_many :trainings
  validates :name, :description, presence: true
  validates :name, uniqueness: true


  def label
    name
  end
end
