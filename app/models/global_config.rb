# frozen_string_literal: true

class GlobalConfig < ApplicationRecord
  acts_as_tenant(:account)
  encrypts :learning_company_id
  encrypts :learning_api_key
  encrypts :learning_sso_secret
  validate :check_record, on: :create # please not that validate in this case is singular
  has_one_attached :app_logo
  has_one_attached :app_favicon
  validate :correct_app_logo_mime_type
  belongs_to :account
  delegate :active_plan, to: :account

  def lms_client
    @client ||= Learning360::Client.new do |learning_client|
      learning_client.api_key = learning_api_key
      learning_client.company_id = learning_company_id
    end.init!
  end

  def present_active_plan
    active_plan.name.capitalize
  end

  private

  def check_record
    errors[:base] << 'You can only have one active Global config' if GlobalConfig.find_by(account_id: account_id)
  end

  def correct_app_logo_mime_type
    errors.add(:app_logo, 'Must be a SVG or a PNG file') if app_logo.attached? && app_logo.content_type.in?(%w[svg png])
  end
end
