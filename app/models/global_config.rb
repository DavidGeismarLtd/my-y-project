# frozen_string_literal: true

class GlobalConfig < ApplicationRecord
  acts_as_tenant(:account)
  encrypts :learning_company_id
  encrypts :learning_api_key
  encrypts :learning_sso_secret
  validates_format_of :lms_base_url, with: %r{.*/\z}, allow_blank: true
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

  def account_name
    account.name
  end

  def account_subdomain
    account.subdomain
  end

  def account_owner
    account.account_owner.email
  end

  private

  def check_record
    errors[:base] << 'You can only have one active Global config' if GlobalConfig.exists?(account_id: account_id)
  end
end
