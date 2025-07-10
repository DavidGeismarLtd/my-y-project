module Api
  module V1
    class AccountsController < BaseController
      def create_rise_up_account
        result = ActsAsTenant.without_tenant do
          RiseUp::CreateAccountFromLmsService.call(rise_up_account_params.to_h)
        end
        if result[:status] == 'success'
          render json: {
            status: 'success',
            message: result[:message],
            data: { account_id: result[:account_id], params: result[:decrypted_params] }
          }, status: :ok
        else
          render json: {
            status: 'error',
            message: result[:message],
            errors: Array(result[:errors])
          }, status: :unprocessable_entity
        end
      end

      def validate_yunoo_subdomain_availability
        account = ActsAsTenant.without_tenant do
          Account.find_by(
            subdomain: params[:subdomain],
            domain: ENV.fetch('APP_DOMAIN')
          )
        end

        render json: { subdomain_available: account.nil? }, status: :ok
      end

      def create_rise_up_account_test_payload
        result = RiseUp::CreateAccountTestPayloadService.call(
          params: create_rise_up_account_test_payload_params
        )
        render json: result, status: :ok
      end

      def show
        ActsAsTenant.without_tenant do
          @account = Account.find(params[:id])
        end
      end

      def create_demo_account
        DemoAccountMailer.with(request_body: request.body.read).new_demo_account_attempt_creation.deliver_later
        company_domain = params['companyDomain'] || params['Domain']
        return render json: { error: 'Company domain missing' }, status: :bad_request unless company_domain.present?

        subdomain = params['yunoo_subdomain'] || params['companyName']&.parameterize&.downcase || company_domain&.parameterize&.downcase
        existing_account = Account.find_by(subdomain:, domain: ENV.fetch('APP_DOMAIN'))
        account = existing_account || DemoAccountCreationService.call(
          subdomain:,
          account_owner_email: 'davidgeismar@yunoo.io',
          default_language_code: params['default_language_code'],
          default_currency_code: params['default_currency_code'],
          with_lms_sync: params['with_lms_sync'] || true,
          lms_type: params['lms_type'] || 'three_sixty_learning',
          theme: params['theme'] || false,
          enterprise_features: params['enterprise_features'] || false,
          with_payment_processor_sync: params['with_payment_processor_sync'] || true,
          company_domain:,
          logo_url: params['logo_url'] || nil,
          openai: params['openai'] || true,
          context: params['context'] || nil,
          industry: params['industry'] || nil,
          extra_language_codes: params['extra_language_codes'] || [],
          extra_currency_codes: params['extra_currency_codes'] || []
        )

        if account.persisted?
          render json: { status: 'success', message: 'Demo account created' }, status: :ok
        else
          render json: { status: 'error', message: 'Failed to create account' }, status: :unprocessable_entity
        end
      end

      private

      def rise_up_account_params
        # Ensure required keys are present
        required_keys = %i[subdomain default_language_code default_currency_code account_owner_email]
        missing_keys = required_keys.select { |key| params[key].blank? }

        if missing_keys.any?
          raise ActionController::ParameterMissing, "Missing required parameters: #{missing_keys.join(', ')}"
        end

        # Permit the parameters
        params.permit(
          :subdomain,
          :default_language_code,
          :default_currency_code,
          :account_owner_email,
          :account_owner_first_name,
          :account_owner_last_name,
          :rise_up_private_api_key,
          :rise_up_public_api_key,
          :rise_up_sso_secret,
          :rise_up_base_url,
          :rise_up_session_mode,
          :logo_url,
          :btn_primary_background_color,
          :background_gradient_end,
          :background_gradient_start,
          extra_language_codes: [],
          extra_currency_codes: [],
          managers: []
        )
      end
    end
  end
end