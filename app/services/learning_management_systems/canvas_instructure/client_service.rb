module LearningManagementSystems
  module CanvasInstructure
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        ::CanvasInstructure::Client.new do |learning_client|
          learning_client.host = global_config.canvas_instructure_base_url
          learning_client.token_storage = global_config
          learning_client.api_access_token = global_config.canvas_api_access_token
        end.init!
      end
    end
  end
end
