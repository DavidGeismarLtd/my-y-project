module LearningManagementSystems
  module RiseUp
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        client = ::RiseUp::Client.new(
          public_key: global_config.rise_up_public_api_key,
          private_key: global_config.rise_up_private_api_key,
          token_storage: global_config,
          mode: global_config.account.riseup_mode,
          cloud: global_config.account.riseup_cloud
        ).init!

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
