# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :avatar
  validates :first_name, :last_name, :bio, :email, presence: true
  validates_length_of :headline, maximum: 30, allow_blank: true
  scope :az_sorted, -> { order(:last_name) }
  scope :featured, -> { where(featured: true) }

  def full_name
    "#{first_name} #{last_name}"
  end
end
