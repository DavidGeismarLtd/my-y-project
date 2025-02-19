# app/services/rise_up/create_account_from_lms_service.rb
module RiseUp
  class CreateAccountFromLmsService < ApplicationService
    attr_accessor :params

    def initialize(params)
      self.params = params
    end

    def call
      # Fetch and decrypt parameters
      # remove encryption for now
      decrypted_params = params

      # log the decrypted params
      Rails.logger.info("Decrypted params: #{decrypted_params}")
      # Find or create the account
      subdomain = decrypted_params['subdomain'].downcase
      existing_account = Account.find_by(subdomain:, domain: ENV.fetch('APP_DOMAIN'))

      return { status: 'error', message: 'Account already exists' } if existing_account.present?

      decrypted_params = decrypted_params.to_h.symbolize_keys!
      decrypted_params.merge!(lms_type: 'rise_up', enterprise_features: true)
      demo_status = decrypted_params['demo_status']
      account = if demo_status == 'true'
                  create_demo_account(decrypted_params)
                else
                  create_new_account(decrypted_params)
                end

      if account.persisted?
        Rails.logger.info("Account created successfully: #{account.id}")
        {
          status: 'success',
          message: 'Account created successfully',
          account_id: account.id,
          decrypted_params:
        }
      else
        {
          status: 'error',
          message: 'Account creation failed',
          errors: account.errors.full_messages # Detailed error messages from ActiveRecord
        }
      end
      # rescue OpenSSL::Cipher::CipherError => e
      #   { status: 'error', message: 'Decryption failed', error: e.message }
    end

    private

    # Fetch and decrypt parameters from the request
    def fetch_and_decrypt_params
      encrypted_data = params['encrypted_data']
      iv = params['iv']
      tag = params['tag']

      decrypted_data = decrypt_data(encrypted_data, iv, tag)
      JSON.parse(decrypted_data)
    end

    # Decrypt the encrypted data using AES-256-GCM
    def decrypt_data(encrypted_data, iv, tag)
      decipher = OpenSSL::Cipher.new('aes-256-gcm')
      decipher.decrypt
      decipher.key = ENV.fetch('RISE_UP_ENCRYPTION_KEY')
      decipher.iv = Base64.decode64(iv)
      decipher.auth_tag = Base64.decode64(tag)

      decipher.update(Base64.decode64(encrypted_data)) + decipher.final
    end

    def create_demo_account
      ::DemoAccountCreationService.call(
        account_params.merge(demo_account_params)
      )
    end

    # Create a new account with the given decrypted parameters
    def create_new_account(account_params)
      ::RiseUp::AccountCreationFromLmsService.call(
        **account_params
      )
    end

    def demo_account_params
      {
        industry: decrypted_params['industry'],
        context: decrypted_params['context'],
        openai: decrypted_params['openai'],
        with_payment_processor_sync: decrypted_params['with_payment_processor_sync'] || true,
        with_lms_sync: decrypted_params['with_lms_sync'] || true,
        company_domain: decrypted_params['company_domain'],
        logo_url: decrypted_params['logo_url'],
        with_lms_item: decrypted_params['with_lms_item'] || false,
        rise_up_session_mode: decrypted_params['rise_up_session_mode'] || 'session',
        riseup_mode: decrypted_params['riseup_mode'] || 'production'
      }
    end

    def account_params
      {
        subdomain: decrypted_params['subdomain'].downcase,
        account_owner_email: decrypted_params['account_owner_email'],
        default_language_code: determine_default_language_code,
        default_currency_code: determine_default_currency,
        with_lms_sync: true,
        lms_type: 'rise_up',
        with_maglev: false,
        enterprise_features: false,
        logo_url: decrypted_params['logo_url'] || nil,
        rise_up_base_url: decrypted_params['rise_up_base_url'],
        rise_up_private_api_key: decrypted_params['rise_up_private_api_key'],
        rise_up_public_api_key: decrypted_params['rise_up_public_api_key'],
        rise_up_sso_secret: decrypted_params['rise_up_sso_secret'],
        rise_up_session_mode: decrypted_params['rise_up_session_mode'] || 'session_group',
        extra_language_codes: decrypted_params['extra_language_codes'] || [],
        extra_currency_codes: decrypted_params['extra_currency_codes'] || [],
        background_gradient_end: decrypted_params['background_gradient_end'] || "#EDFBF4",
        background_gradient_start: decrypted_params['background_gradient_start'] || "#EDFBF4",
        base_text_color: decrypted_params['base_text_color'] || "#140027",
        btn_primary_background_color: decrypted_params['btn_primary_background_color'] || "#F44B02",
        btn_primary_text_color: decrypted_params['btn_primary_text_color'] || "#FFFAFC",
        btn_secondary_background_color: decrypted_params['btn_secondary_background_color'] || "#2E3463",
        btn_secondary_text_color: decrypted_params['btn_secondary_text_color'] || "#FFFAFC",
        btn_tertiary_background_color: decrypted_params['btn_tertiary_background_color'] || "#E4F3EF",
        btn_tertiary_text_color: decrypted_params['btn_tertiary_text_color'] || "#2E3463",
        callback_modal_background: decrypted_params['callback_modal_background'] || "#0575e6",
        font_css_rule: decrypted_params['font_css_rule'] || "'Raleway', sans-serif;",
        font_href: decrypted_params['font_href'] || "https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap",
        tag_background_color: decrypted_params['tag_background_color'] || "#FFD029",
        tag_text_color: decrypted_params['tag_text_color'] || "#140027",
        text_color_on_gradient: decrypted_params['text_color_on_gradient'] || "#2E3463"
      }
    end

    def determine_default_language_code
      if params['default_language_code'].present?
        params['default_language_code']
      elsif params['country']
        case params['country']
        when 'United Kingdom', 'Ireland', 'Australia', 'New Zealand', 'Canada', 'United States'
          'en'
        when 'France', 'Belgium', 'Switzerland', 'Canada'
          'fr'
        end
      else
        'fr'
      end
    end

    def determine_default_currency
      if params['default_currency_code'].present?
        params['default_currency_code']
      elsif params['country']
        case params['country']
        when 'United Kingdom', 'Ireland'
          'GBP'
        when 'Australia'
          'AUD'
        when 'New Zealand'
          'NZD'
        when 'Canada'
          'CAD'
        when 'United States'
          'USD'
        when 'France'
          'EUR'
        when 'Belgium'
          'EUR'
        when 'Switzerland'
          'CHF'
        end
      else
        'EUR'
      end
    end
  end
end
