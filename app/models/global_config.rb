# frozen_string_literal: true

# == Schema Information
#
# Table name: global_configs
#
#  id                              :bigint           not null, primary key
#  backoffice_language             :string           default("fr")
#  default_locale                  :string           default("fr")
#  learning_api_key_ciphertext     :text
#  learning_company_id_ciphertext  :text
#  learning_sso_secret_ciphertext  :text
#  lms_base_url                    :string
#  maintenance_message             :text
#  maintenance_mode                :boolean          default(FALSE)
#  program_index_meta_description  :text
#  program_index_og_description    :text
#  program_index_og_title          :string
#  program_index_seo_title         :string
#  stripe_account                  :jsonb            not null
#  stripe_account_link             :jsonb            not null
#  account_id                      :bigint           not null
#  google_analytics_account_id     :string
#  google_analytics_measurement_id :string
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
class GlobalConfig < ApplicationRecord
  include TranslatableSupport
  translates :program_index_meta_description, :program_index_og_description, type: :text
  translates :program_index_og_title, :program_index_seo_title, type: :string
  acts_as_tenant(:account)
  encrypts :learning_company_id
  encrypts :learning_api_key
  encrypts :learning_sso_secret
  validates_format_of :lms_base_url, with: %r{.*/\z}, allow_blank: true
  has_many :global_configs_languages, dependent: :destroy
  has_many :languages, through: :global_configs_languages
  belongs_to :account
  delegate :active_plan, to: :account
  has_one_attached :program_index_og_image

  alias available_languages languages

  def lms_client
    @client ||= Learning360::Client.new do |learning_client|
      learning_client.api_key = learning_api_key
      learning_client.company_id = learning_company_id
    end.init!
  end

  def available_languages_codes
    available_languages.pluck(:code)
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
