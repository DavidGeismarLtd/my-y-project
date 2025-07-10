# frozen_string_literal: true

# == Schema Information
#
# Table name: global_configs
#
#  id                                          :bigint           not null, primary key
#  activate_authors_module                     :boolean          default(FALSE), not null
#  active_categories_filter                    :boolean          default(FALSE), not null
#  active_checkout_types_filter                :boolean          default(FALSE), not null
#  active_duration_filter                      :boolean          default(FALSE)
#  active_entities_filter                      :boolean          default(FALSE), not null
#  active_facebook_login                       :boolean          default(FALSE), not null
#  active_fundings_filter                      :boolean          default(FALSE), not null
#  active_google_login                         :boolean          default(FALSE), not null
#  active_languages_filter                     :boolean          default(FALSE), not null
#  active_skills_filter                        :boolean          default(FALSE), not null
#  admin_primary_color                         :string           default("#2E3463")
#  backoffice_language                         :string           default("fr")
#  bank_account_name                           :string
#  bic                                         :string
#  billing_details_city                        :string
#  billing_details_company_name                :string
#  billing_details_company_number              :string
#  billing_details_country                     :string
#  billing_details_current_increment           :integer          default(0)
#  billing_details_email                       :string
#  billing_details_invoice_prefix              :string
#  billing_details_line_1                      :string
#  billing_details_line_2                      :string
#  billing_details_send_invoice_after_checkout :boolean          default(FALSE), not null
#  billing_details_tax_number                  :string
#  billing_details_zip_code                    :string
#  canvas_api_access_token_ciphertext          :text
#  canvas_instructure_base_url                 :string
#  email_notifications_activated               :boolean          default(FALSE)
#  email_recipients                            :string
#  enable_contact_page                         :boolean          default(TRUE), not null
#  enable_search                               :boolean          default(FALSE), not null
#  google_map_api_key_ciphertext               :text
#  iban                                        :string
#  live_paystack_private_key_ciphertext        :text
#  live_paystack_public_key_ciphertext         :text
#  live_stripe_account_api_key_ciphertext      :text
#  live_stripe_public_api_key_ciphertext       :text
#  live_stripe_webhook_signature_ciphertext    :text
#  maintenance_mode                            :boolean          default(FALSE), not null
#  moodle_api_key_ciphertext                   :text
#  moodle_jwt_private_key_pem_ciphertext       :text
#  moodle_jwt_public_key_pem                   :text
#  moodle_lms_base_url                         :string
#  revocation_notice_period_in_days            :integer          default(5)
#  rise_up_access_token_details                :jsonb
#  rise_up_base_url                            :string
#  rise_up_private_api_key_ciphertext          :text
#  rise_up_public_api_key_ciphertext           :text
#  rise_up_sso_secret_ciphertext               :text
#  root_redirect_url                           :string
#  send_customer_confirmation_email            :boolean          default(FALSE), not null
#  show_filters_on_homepage                    :boolean          default(FALSE), not null
#  stripe_account                              :jsonb            not null
#  stripe_account_link                         :jsonb
#  stripe_checkout_allow_promo_code            :boolean          default(TRUE)
#  stripe_tax                                  :boolean          default(FALSE), not null
#  subscription_grace_period_in_days           :integer          default(0)
#  support_email                               :string
#  support_phone_number                        :string
#  test_paystack_private_key_ciphertext        :text
#  test_paystack_public_key_ciphertext         :text
#  test_stripe_account_api_key_ciphertext      :text
#  test_stripe_public_api_key_ciphertext       :text
#  test_stripe_webhook_signature_ciphertext    :text
#  three_sixty_learning_api_key_ciphertext     :text
#  three_sixty_learning_base_url               :string
#  three_sixty_learning_company_id_ciphertext  :text
#  three_sixty_learning_sso_secret_ciphertext  :text
#  timezone                                    :string           default("UTC"), not null
#  created_at                                  :datetime         not null
#  updated_at                                  :datetime         not null
#  account_id                                  :bigint           not null
#  default_canvas_instructure_account_id       :string
#  google_tag_manager_container_id             :string
#  rise_up_partner_id                          :string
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
  include EmailRecipientsSupport

  after_initialize :generate_moodle_jwt_keys, if: -> { moodle_jwt_private_key_pem.blank? && account.lms_type_moodle? }
  # INSERT_NEW_LMS_SECRETS
  has_encrypted :canvas_api_access_token
  has_encrypted :three_sixty_learning_company_id, key_attribute: 'learning_company_id_ciphertext'
  has_encrypted :three_sixty_learning_api_key, key_attribute: 'learning_api_key_ciphertext'
  has_encrypted :three_sixty_learning_sso_secret, key_attribute: 'learning_sso_secret_ciphertext'
  has_encrypted :moodle_api_key
  has_encrypted :rise_up_public_api_key
  has_encrypted :rise_up_private_api_key
  has_encrypted :rise_up_sso_secret
  has_encrypted :moodle_jwt_private_key_pem
  has_encrypted :test_stripe_account_api_key
  has_encrypted :live_stripe_account_api_key
  has_encrypted :test_stripe_webhook_signature
  has_encrypted :live_stripe_webhook_signature
  has_encrypted :test_paystack_public_key
  has_encrypted :test_paystack_private_key
  has_encrypted :live_paystack_public_key
  has_encrypted :live_paystack_private_key
  has_encrypted :google_map_api_key
  # assets
  has_one_attached :favicon, dependent: :detach
  # Ensure URL ends with a trailing slash
  validates_format_of :moodle_lms_base_url,
                      with: %r{\Ahttps?://\S+/\z},
                      allow_blank: true,
                      message: 'must be a valid URL with a trailing slash'

  validates_format_of :three_sixty_learning_base_url,
                      with: %r{\Ahttps?://\S+/\z},
                      allow_blank: true,
                      message: 'must be a valid URL with a trailing slash'

  # More general URL (no trailing slash required)
  validates_format_of :rise_up_base_url,
                      with: %r{\Ahttps?://[\w.\-]+(:\d+)?(?:/[\w.\-]*)*(?:\?.*)?\z},
                      allow_blank: true,
                      message: 'must be a valid URL'

  validates_format_of :root_redirect_url,
                      with: %r{\Ahttps?://[\w.\-]+(:\d+)?(?:/[\w.\-]*)*(?:\?.*)?\z},
                      allow_blank: true,
                      message: 'must be a valid URL'
  # validates_format_of :email_recipient, with: Devise.email_regexp, allow_blank: true
  validate :check_record, on: :create # please not that validate in this case is singular

  after_save :reset_cache

  delegate :default_currency_code, :default_language_code, :alternate_languages, :alternate_currencies,
           :present_alternate_currencies_codes, :present_alternate_languages_codes, to: :account

  def lms_client
    # cant memoize here because of rise up that needs
    # to reinstantiate the client if token expired
    # Is there a better way to do this? @Benoit
    set_lms_client
  end

  def payment_processor_credentials_present?(payment_processor, mode)
    case payment_processor
    when 'stripe'
      send("#{mode}_stripe_account_api_key").present?
    when 'paystack'
      send("#{mode}_paystack_private_key").present? && send("#{mode}_paystack_public_key").present?
    end
  end

  def next_invoice_number
    "#{billing_details_invoice_prefix}#{billing_details_current_increment + 1}"
  end

  def account_name
    account.name
  end

  def account_subdomain
    account.subdomain
  end

  def bank_details
    "#{iban} - #{bic} - #{bank_account_name}"
  end

  def account_owner
    account.account_owner.email
  end

  def should_regenerate_rise_up_access_token?
    saved_change_to_rise_up_private_api_key? || saved_change_to_rise_up_public_api_key?
  end

  def human_timezone
    active_support_timezone = ActiveSupport::TimeZone[timezone]
    return 'Timezone not found' unless active_support_timezone

    active_support_timezone.tzinfo.name
  end

  private

  def generate_moodle_jwt_keys
    rsa = OpenSSL::PKey::RSA.new(2048)
    self.moodle_jwt_private_key_pem = rsa.to_pem
    self.moodle_jwt_public_key_pem  = rsa.public_key.to_pem
  end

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
