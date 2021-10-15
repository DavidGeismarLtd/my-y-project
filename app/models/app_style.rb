class AppStyle < ApplicationRecord
  include AppStyleConfig
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :app_logo
  has_one_attached :app_logo_footer
  has_one_attached :app_favicon
  validate :correct_app_logo_mime_type
  validate :check_record, on: :create # please not that validate in this case is singular

  private

  def correct_app_logo_mime_type
    errors.add(:app_logo, 'Must be a SVG or a PNG file') if app_logo.attached? && app_logo.content_type.in?(%w[svg png])
  end

  def check_record
    logger.debug "set_account account: #{account_id}"
    errors[:base] << 'Seulement un seul style possible' if AppStyle.exists?(account_id: account_id)
  end
end
