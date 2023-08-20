# frozen_string_literal: true

# == Schema Information
#
# Table name: global_configs
#
#  id                                                              :bigint           not null, primary key
#  activate_authors_module                                         :boolean          default(FALSE)
#  active_checkout_types_filter                                    :boolean          default(TRUE)
#  active_fundings_filter                                          :boolean          default(FALSE)
#  active_languages_filter                                         :boolean          default(TRUE)
#  active_skills_filter                                            :boolean          default(TRUE)
#  backoffice_language                                             :string           default("fr")
#  email_recipient                                                 :string
#  enable_search                                                   :boolean          default(FALSE)
#  enable_sign_ups                                                 :boolean          default(TRUE)
#  forced_revocation_required_action_notification_before_due_date_ :integer          default(5)
#  maintenance_mode                                                :boolean          default(FALSE)
#  moodle_api_key_ciphertext                                       :text
#  moodle_lms_base_url                                             :string
#  rise_up_access_token_details                                    :jsonb
#  rise_up_base_url                                                :string
#  rise_up_private_api_key_ciphertext                              :text
#  rise_up_public_api_key_ciphertext                               :text
#  rise_up_sso_secret_ciphertext                                   :text
#  send_customer_confirmation_email                                :boolean          default(TRUE)
#  show_filters_on_homepage                                        :boolean          default(FALSE)
#  stripe_account                                                  :jsonb            not null
#  stripe_account_link                                             :jsonb
#  stripe_invoicing                                                :boolean          default(FALSE)
#  subscription_grace_period_in_days                               :integer          default(0)
#  support_email                                                   :string
#  support_phone_number                                            :string
#  three_sixty_learning_api_key_ciphertext                         :text
#  three_sixty_learning_base_url                                   :string
#  three_sixty_learning_company_id_ciphertext                      :text
#  three_sixty_learning_sso_secret_ciphertext                      :text
#  account_id                                                      :bigint           not null
#  google_tag_manager_container_id                                 :string
#  rise_up_partner_id                                              :string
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
  # secrets
  has_encrypted :three_sixty_learning_company_id, key_attribute: 'learning_company_id_ciphertext'
  has_encrypted :three_sixty_learning_api_key, key_attribute: 'learning_api_key_ciphertext'
  has_encrypted :three_sixty_learning_sso_secret, key_attribute: 'learning_sso_secret_ciphertext'
  has_encrypted :moodle_api_key
  has_encrypted :rise_up_public_api_key
  has_encrypted :rise_up_private_api_key
  has_encrypted :rise_up_sso_secret
  # validations
  validates_format_of :moodle_lms_base_url, with: %r{.*/\z}, allow_blank: true
  validates_format_of :three_sixty_learning_base_url, with: %r{.*/\z}, allow_blank: true
  validates_format_of :rise_up_base_url, with: %r{.*/\z}, allow_blank: true

  validates_format_of :email_recipient, with: Devise.email_regexp, allow_blank: true
  validate :check_record, on: :create # please not that validate in this case is singular

  after_save :reset_cache

  delegate :default_currency_code, :default_language_code, :alternate_languages, :alternate_currencies, to: :account

  def lms_client
    # cant memoize here because of rise up that needs
    # to reinstantiate the client if token expired
    # Is there a better way to do this? @Benoit
    set_lms_client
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

  def set_lms_client
    LmsType.namespace_for(account.lms_type)::ClientService.call(global_config: self)
  end

  def check_record
    errors[:base] << 'You can only have one active Global config' if GlobalConfig.exists?(account_id:)
  end

  def reset_cache
    account.save
  end
end
