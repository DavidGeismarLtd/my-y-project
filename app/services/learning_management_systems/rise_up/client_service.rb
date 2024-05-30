module LearningManagementSystems
  module RiseUp
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        client = ::RiseUp::Client.new do |learning_client|
          learning_client.public_key = global_config.rise_up_public_api_key
          learning_client.private_key = global_config.rise_up_private_api_key
          learning_client.token_storage = global_config
          learning_client.mode = global_config.account.riseup_mode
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
