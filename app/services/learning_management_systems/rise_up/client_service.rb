module LearningManagementSystems
  module RiseUp
    class ClientService < ApplicationService
      attr_accessor :global_config
      RETRY_LIMIT = 3

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def expired_token_handler
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
        @retries = @retries ? @retries + 1 : 1
        @retries > RETRY_LIMIT ? raise(e) : retry
      end

      def call
        client = ::RiseUp::Client.new do |learning_client|
          learning_client.public_key = global_config.rise_up_public_api_key
          learning_client.private_key = global_config.rise_up_private_api_key
          learning_client.expired_token_handler = () -> expired_token_handler
        end.init!

        if global_config.rise_up_access_token_details.nil?
          token_details = client.authenticate
          global_config.update(
            rise_up_access_token_details: token_details
          )
        end
        client.access_token_details = global_config.rise_up_access_token_details
        client.access_token = global_config.rise_up_access_token_details['access_token']
        client
      end
    end
  end
end
