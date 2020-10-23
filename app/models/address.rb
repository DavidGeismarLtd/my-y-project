class Address < ApplicationRecord
  belongs_to :user
  validates :first_name, :last_name, :line_1, :zipcode, :city, presence: true
end
