# frozen_string_literal: true

class GlobalConfig < ApplicationRecord
  acts_as_tenant(:account)
  validate :check_record, on: :create # please not that validate in this case is singular
  has_one_attached :app_logo
  validate :correct_app_logo_mime_type
  belongs_to :account

  private

  def check_record
    errors[:base] << 'You can only have one active Global config' if GlobalConfig.all.count === 1
  end

  def correct_app_logo_mime_type
    errors.add(:app_logo, 'Must be a SVG or a PNG file') if app_logo.attached? && app_logo.content_type.in?(%w[svg png])
  end
end
