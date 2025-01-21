module Api
  module V1
    class AccountsController < BaseController
      def create_rise_up_account
        result = RiseUp::CreateAccountFromLmsService.call(params)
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

      def create_rise_up_account_test_payload
        result = RiseUp::CreateAccountTestPayloadService.call(
          params: create_rise_up_account_test_payload_params
        )
        render json: result, status: :ok
      end

      def show
        @account = Account.find(params[:id])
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
          with_maglev: params['with_maglev'] || false,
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
    end
  end
end
