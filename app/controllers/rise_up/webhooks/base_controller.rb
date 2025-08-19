module RiseUp
  module Webhooks
    class BaseController < ApplicationController
      include TenantSetter
      skip_before_action :authenticate_user!
      skip_before_action :verify_authenticity_token
      before_action :verify_hmac_signature!
      before_action :set_tenant_from_company_id!

      private

      # --- Tenant scoping ---
      def set_tenant_from_company_id!
        cid = params[:company_id] || parsed_body['company_id']
        Rails.logger.info "Setting tenant for company ID: #{cid.inspect}"
        # Adjust the lookup to your schema (e.g., company.lms_id or company.external_id)
        company = Account.find_by(rise_up_company_id: cid.to_s)
        return render json: { error: 'Unknown company' }, status: :unauthorized unless company

        ActsAsTenant.current_tenant = company
      end


      def parsed_body
        @parsed_body ||= begin
          # params may already be parsed, but for signature we need the raw body anyway.
          JSON.parse(request.raw_post) rescue {}
        end
      end


      # --- HMAC verification ---
      # Expect a header like:
      #   X-RiseUp-Signature: sha256=<hex>
      # or plain hex in: X-RiseUp-Signature / X-Hub-Signature-256 / X-Signature
      def verify_hmac_signature!
        raw = request.raw_post
        provided = extract_signature_header
        Rails.logger.info "Verifying HMAC signature for payload: #{raw.inspect}"
        Rails.logger.info "Provided signature: #{provided.inspect}"
        return render json: { error: 'Missing signature' }, status: :unauthorized if provided.blank?
        
        # We need the company secret; use company_id from raw payload to avoid spoofing via params.
        cid = (JSON.parse(raw)['company_id'] rescue nil) || params[:company_id]
        secret = webhook_secret_for_company_id(cid.to_s)
        Rails.logger.info "Using secret for company ID #{cid}: #{secret.inspect}"
        return render json: { error: 'Unknown company' }, status: :unauthorized if secret.blank?

        expected = OpenSSL::HMAC.hexdigest('sha256', secret, raw)

        unless secure_compare(provided, expected)
          return render json: { error: 'Invalid signature' }, status: :unauthorized
        end
      end


      def webhook_secret_for_company_id(company_id)
        return nil if company_id.blank?
        # Adjust to where you store the secret. Examples:
        # Company.find_by(lms_id: company_id)&.webhook_secret
        # RiseUp::TenantSecret.find_by(company_id: company_id)&.secret
        Account.find_by(lms_id: company_id.to_s)&.hmac_webhook_signature_secret
      end

      def extract_signature_header
        Rails.logger.info "Extracting signature header from request headers: #{request.headers.inspect}"
        header = request.headers['X_RISEUP_SIGNATURE']
        return if header.blank?

        # Accept either "sha256=<hex>" or just "<hex>"
        if header.include?('=')
          scheme, value = header.split('=', 2)
          return value if scheme.to_s.downcase == 'sha256'
          return nil
        end

        header
      end

      def secure_compare(a, b)
        return false if a.blank? || b.blank? || a.bytesize != b.bytesize
        ActiveSupport::SecurityUtils.secure_compare(a, b)
      end
    end
  end
end