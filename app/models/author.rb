# frozen_string_literal: true

# == Schema Information
#
# Table name: authors
#
#  id         :bigint           not null, primary key
#  bio        :text
#  email      :string           default("pedagogie@ecommerce-premium.com")
#  featured   :boolean          default(FALSE)
#  first_name :string
#  headline   :string
#  last_name  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_authors_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Author < ApplicationRecord
  extend Mobility
  TRANSLATABLE_ATTRIBUTES = {
    bio: :text,
    headline: :string
  }
  translates :bio, type: :text
  translates :headline, type: :string
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :avatar
  has_many :programs, dependent: :nullify
  validates :first_name, :last_name, :bio, :email, presence: true
  validates_length_of :headline, maximum: 30, allow_blank: true
  validates :avatar, attached: true, content_type: %i[png jpg jpeg], size: {
    less_than: 1.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }
  scope :az_sorted, -> { order(:last_name) }
  scope :featured, -> { where(featured: true) }

  def self.translatable_attributes
    TRANSLATABLE_ATTRIBUTES
  end

  def present_for_translation
    "Author - #{full_name} - #{email}"
  end

  def full_name
    "#{first_name} #{last_name}"
  end
end
