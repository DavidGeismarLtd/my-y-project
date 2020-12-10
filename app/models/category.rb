class Category < ApplicationRecord
  has_many :programs
  validates :name, :description, presence: true
  validates :name, uniqueness: true

  pluck(:name).each do |kind|
    define_method("#{kind}?") do
      name == kind
    end
  end
  
  def label
    name
  end
end
