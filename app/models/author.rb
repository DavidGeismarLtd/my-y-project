# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :avatar
  has_many :programs, dependent: :nullify
  validates :first_name, :last_name, :bio, :email, presence: true
  validates_length_of :headline, maximum: 30, allow_blank: true
  validates :avatar, attached: true, content_type: %i[png jpg jpeg], size: {
    less_than: 1.megabytes,
    message: I18n.t('activerecord.errors.models.author.avatar_file_size_to_big')
  }
  scope :az_sorted, -> { order(:last_name) }
  scope :featured, -> { where(featured: true) }

  def full_name
    "#{first_name} #{last_name}"
  end
end
