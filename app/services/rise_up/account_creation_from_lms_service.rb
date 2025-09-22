require 'open-uri'
require 'tempfile'

module RiseUp
  class AccountCreationFromLmsService < AccountCreationService
    attr_accessor :with_lms_sync, :logo_url,
                  :rise_up_session_mode,
                  :rise_up_sso_secret,
                  :rise_up_base_url,
                  :rise_up_private_api_key,
                  :rise_up_public_api_key,
                  :rise_up_partner_id,
                  :background_gradient_end,
                  :background_gradient_start,
                  :btn_primary_background_color,
                  :btn_primary_text_color,
                  :font_css_rule,
                  :font_href,
                  :text_color_on_gradient,
                  :riseup_cloud,
                  :rise_up_company_id,
                  :rise_up_hmac_webhook_signature_secret,
                  :live_stripe_account_api_key

    def initialize(
      subdomain:,
      account_owner_email:,
      default_language_code: 'fr',
      default_currency_code: 'EUR',
      lms_type: 'rise_up',
      enterprise_features: true,
      rise_up_sso_secret:,
      rise_up_base_url:,
      rise_up_private_api_key:,
      rise_up_public_api_key:,
      account_owner_first_name: nil,
      account_owner_last_name: nil,
      managers: [],
      extra_language_codes: [],
      extra_currency_codes: [],
      logo_url: nil,
      with_stripe_account: true,
      with_lms_sync: true,
      theme: nil,
      rise_up_session_mode: nil,
      rise_up_partner_id: nil,
      background_gradient_end: nil,
      background_gradient_start: nil,
      btn_primary_background_color: nil,
      btn_primary_text_color: nil,
      font_css_rule: nil,
      font_href: nil,
      text_color_on_gradient: nil,
      rise_up_company_id: nil,
      rise_up_hmac_webhook_signature_secret: nil,
      live_stripe_account_api_key: nil,
      riseup_cloud: 'aws'
    )
      super(
        subdomain: subdomain,
        account_owner_email: account_owner_email,
        account_owner_first_name: account_owner_first_name,
        account_owner_last_name: account_owner_last_name,
        managers: managers,
        default_language_code: default_language_code,
        extra_language_codes: extra_language_codes,
        default_currency_code: default_currency_code,
        extra_currency_codes: extra_currency_codes,
        lms_type: lms_type,
        enterprise_features: enterprise_features,
        with_stripe_account: with_stripe_account,
        rise_up_session_mode: rise_up_session_mode,
        theme: theme,
        riseup_cloud: riseup_cloud,
        rise_up_company_id: rise_up_company_id,
        rise_up_hmac_webhook_signature_secret: rise_up_hmac_webhook_signature_secret,
      )
      
      self.with_lms_sync = with_lms_sync
      self.logo_url = logo_url
      self.rise_up_base_url = rise_up_base_url
      self.rise_up_private_api_key = rise_up_private_api_key
      self.rise_up_public_api_key = rise_up_public_api_key
      self.rise_up_sso_secret = rise_up_sso_secret
      self.rise_up_partner_id = rise_up_partner_id
      self.rise_up_hmac_webhook_signature_secret = rise_up_hmac_webhook_signature_secret
      self.riseup_cloud = riseup_cloud
      self.rise_up_company_id = rise_up_company_id
      self.live_stripe_account_api_key = live_stripe_account_api_key
    
      defaults = AccountDefaults.app_styles
    
      self.background_gradient_end   = background_gradient_end.presence || defaults[:background_gradient_end]
      self.background_gradient_start  = background_gradient_start.presence || defaults[:background_gradient_start]
      self.btn_primary_background_color = btn_primary_background_color.presence || defaults[:btn_primary_background_color]
      self.btn_primary_text_color     = btn_primary_text_color.presence || defaults[:btn_primary_text_color]
      self.font_css_rule              = font_css_rule.presence || defaults[:font_css_rule]
      self.font_href                  = font_href.presence || defaults[:font_href]
      self.text_color_on_gradient     = text_color_on_gradient.presence || defaults[:text_color_on_gradient]
      self.rise_up_session_mode       = rise_up_session_mode.presence || AccountDefaults.rise_up_session_mode
    end
                  

    def call
      super
      @account.global_config.update(
        rise_up_base_url:,
        rise_up_private_api_key:,
        rise_up_public_api_key:,
        rise_up_sso_secret:,
        rise_up_partner_id:,
        live_stripe_account_api_key:
      )
      sync_with_lms if with_lms_sync
      app_style = @account.app_style
      app_style.update(style_config_params) if base_style_config?
      attach_logos if logo_url.present?
      @account
    end

    protected

    def attach_logos
      start_time = Time.now
      app_style = @account.app_style
      app_style.app_logo.attach(io: URI.open(logo_url), filename: 'logo.png')
      app_style.app_logo_footer.attach(io: URI.open(logo_url), filename: 'logo_footer.png')
      app_style.app_favicon.attach(io: URI.open(logo_url), filename: 'favicon.png')
      end_time = Time.now
      elapsed_time = end_time - start_time
      Rails.logger.info "-----------------------Time taken to attach logos : #{elapsed_time.round(4)} seconds--------------------------------------------------"
    end

    def base_style_config?
      background_gradient_end.present? && background_gradient_start.present? && btn_primary_background_color.present?
    end

    def style_config_params
      {
        background_gradient_end:,
        background_gradient_start:,
        text_color_on_gradient:,
        btn_primary_background_color:,
        btn_primary_text_color:,
        font_css_rule:,
        font_href:
      }
    end

    def sync_with_lms
      SyncWithLmsJob.perform_later(@account.id)
    end
  end
end
