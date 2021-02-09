# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  acts_as_taggable_on :skills
  has_one_attached :avatar
  validates :first_name, :last_name, :bio, :email, presence: true
  scope :scientific_committee, -> { where(scientific_committee: true) }
  scope :az_sorted, -> { order(:last_name) }

  def full_name
    "#{first_name} #{last_name}"
  end
end
