module LearningManagementSystems
  module RiseUp
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        RiseUp::Client.new do |learning_client|
          learning_client.api_key = global_config.three_sixty_learning_api_key
          learning_client.company_id = global_config.three_sixty_learning_company_id
        end.init!
      end
    end
  end
end
