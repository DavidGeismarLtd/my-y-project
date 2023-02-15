# frozen_string_literal: true

# == Schema Information
#
# Table name: global_configs
#
#  id                               :bigint           not null, primary key
#  active_checkout_types_filter     :boolean          default(TRUE)
#  active_fundings_filter           :boolean          default(FALSE)
#  active_languages_filter          :boolean          default(TRUE)
#  active_skills_filter             :boolean          default(TRUE)
#  backoffice_language              :string           default("fr")
#  default_locale                   :string           default("fr")
#  email_recipient                  :string
#  enable_search                    :boolean          default(FALSE)
#  learning_api_key_ciphertext      :text
#  learning_company_id_ciphertext   :text
#  learning_sso_secret_ciphertext   :text
#  lms_base_url                     :string
#  maintenance_mode                 :boolean          default(FALSE)
#  send_customer_confirmation_email :boolean          default(TRUE)
#  show_filters_on_homepage         :boolean          default(FALSE)
#  stripe_account                   :jsonb            not null
#  stripe_account_link              :jsonb            not null
#  stripe_invoicing                 :boolean          default(FALSE)
#  support_email                    :string
#  support_phone_number             :string
#  account_id                       :bigint           not null
#  google_tag_manager_container_id  :string
#
# Indexes
#
#  index_global_configs_on_account_id           (account_id)
#  index_global_configs_on_stripe_account       (stripe_account) USING gin
#  index_global_configs_on_stripe_account_link  (stripe_account_link) USING gin
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#

# TODO: this model should probably be deleted and all its fields and methods moved to account
class GlobalConfig < ApplicationRecord
  include Tenantable
  # associations
  has_many :global_configs_languages, dependent: :destroy
  has_many :languages, through: :global_configs_languages
  # secrets
  has_encrypted :learning_company_id
  has_encrypted :learning_api_key
  has_encrypted :learning_sso_secret
  # validations
  validates_format_of :lms_base_url, with: %r{.*/\z}, allow_blank: true
  validates_format_of :email_recipient, with: Devise.email_regexp, allow_blank: true
  validate :check_record, on: :create # please not that validate in this case is singular
  # delegations
  delegate :active_plan, to: :account

  after_save :reset_cache

  alias available_languages languages

  def lms_client
    @lms_client ||= Learning360::Client.new do |learning_client|
      learning_client.api_key = learning_api_key
      learning_client.company_id = learning_company_id
    end.init!
  end

  # service to enable
  # core_course_get_courses
  #
  def moodle_client
    MoodleRb.new('8e866ce2ed195575b1e11a77808ff28f', 'https://sandbox.moodledemo.net/')
  end

  def available_languages_codes
    available_languages.pluck(:code)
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
    errors[:base] << 'You can only have one active Global config' if GlobalConfig.exists?(account_id:)
  end

  def reset_cache
    account.save
  end
end
