# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  has_one_attached :avatar
  validates :first_name, :last_name, :bio, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end
end
