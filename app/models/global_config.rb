# frozen_string_literal: true

class GlobalConfig < ApplicationRecord
  # include Singleton
  has_one_attached :app_logo
  validate :correct_app_logo_mime_type

  private

  def correct_app_logo_mime_type
    errors.add(:app_logo, 'Must be a SVG or a PNG file') if app_logo.attached? && app_logo.content_type.in?(%w[svg png])
  end
end
