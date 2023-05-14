# when using it, you should define a specific method `detect_locale`
module Lms
  module RiseUp
    module ApiRescue
      extend ActiveSupport::Concern
      RETRY_LIMIT = 3

      def handle_rise_up_expired_token(account, &block)
        block.call
      rescue ::RiseUp::ExpiredTokenError => e
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
        @retries = @retries ? @retries + 1 : 1
        @retries > RETRY_LIMIT ? raise(e) : retry
      end
    end
  end
end
