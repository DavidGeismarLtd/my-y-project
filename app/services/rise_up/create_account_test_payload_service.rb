require 'openssl'
require 'base64'
require 'json'

module RiseUp
  class CreateAccountTestPayloadService < ApplicationService
    attr_accessor :params

    def initialize(params: {})
      self.params = params
    end

    def call
      app_styles = generate_random_app_styles

      # Generate random subdomain and email
      subdomain = params[:subdomain] || "test#{SecureRandom.hex(4)}"
      email = params[:email] || "user_#{SecureRandom.hex(4)}@example.com"

      # Simulated parameters for encryption
      new_params = {
        yunoo_subdomain: subdomain,
        account_owner_email: email,
        default_language_code: params[:default_language_code] || 'fr',
        default_currency_code: params[:default_currency_code] || 'EUR',
        rise_up_base_url: params[:rise_up_base_url] || ENV.fetch('DEMO_RISE_UP_LMS_BASE_URL', nil),
        rise_up_private_api_key: params[:rise_up_private_api_key] || ENV.fetch('DEMO_RISE_UP_PRIVATE_API_KEY', nil),
        rise_up_public_api_key: params[:rise_up_public_api_key] || ENV.fetch('DEMO_RISE_UP_PUBLIC_API_KEY', nil),
        rise_up_sso_secret: params[:rise_up_sso_secret] || ENV.fetch('DEMO_RISE_UP_SSO_SECRET', nil),
        rise_up_session_mode: params[:rise_up_session_mode] || 'session_group',
        extra_language_codes: params[:extra_language_codes] || %w[en],
        extra_currency_codes: params[:extra_currency_codes] || %w[USD]
      }.merge(app_styles).to_json

      # Encrypt the payload
      encrypted_payload = encrypt_data(new_params, ENV.fetch('RISE_UP_ENCRYPTION_KEY', nil))

      # Prepare the final payload to send via Postman
      postman_payload = {
        yunoo_api_key: ENV.fetch('YUNOO_API_KEY', nil), # Unencrypted
        encrypted_data: encrypted_payload[:encrypted_data],
        iv: encrypted_payload[:iv],
        tag: encrypted_payload[:tag]
      }

      JSON.pretty_generate(postman_payload)
    end

    private

    # Encryption method using AES-256-GCM
    def encrypt_data(data, secret)
      cipher = OpenSSL::Cipher.new('aes-256-gcm')
      cipher.encrypt
      iv = cipher.random_iv
      cipher.key = secret
      encrypted_data = cipher.update(data) + cipher.final
      tag = cipher.auth_tag

      {
        iv: Base64.encode64(iv),
        encrypted_data: Base64.encode64(encrypted_data),
        tag: Base64.encode64(tag)
      }
    end

    def generate_random_app_styles
      # Generate random background and font colors
      background_color = format('%06x', SecureRandom.random_number(0xffffff))
      font_color = format('%06x', SecureRandom.random_number(0xffffff))

      # Use the generated colors in the placeholder URL
      logo_url = params[:logo_url] || "https://placehold.jp/#{background_color}/#{font_color}/150x100.png"

      colors = Array.new(10) { format('#%06x', SecureRandom.random_number(0xffffff)) }

      if params[:style_generation] == 'from_logo'
        { logo_url: }
      else
        {
          logo_url:,
          background_gradient_end: params[:background_gradient_end] || colors.sample,
          background_gradient_start: params[:background_gradient_start] || colors.sample,
          base_text_color: params[:base_text_color] || colors.sample,
          btn_primary_background_color: params[:btn_primary_background_color] || colors.sample,
          btn_primary_text_color: params[:btn_primary_text_color] || colors.sample,
          btn_secondary_background_color: params[:btn_secondary_background_color] || colors.sample,
          btn_secondary_text_color: params[:btn_secondary_text_color] || colors.sample,
          btn_tertiary_background_color: params[:btn_tertiary_background_color] || colors.sample,
          btn_tertiary_text_color: params[:btn_tertiary_text_color] || colors.sample,
          callback_modal_background: params[:callback_modal_background] || colors.sample,
          tag_background_color: params[:tag_background_color] || colors.sample,
          tag_text_color: params[:tag_text_color] || colors.sample,
          text_color_on_gradient: params[:text_color_on_gradient] || colors.sample
        }
      end
    end
  end
end
