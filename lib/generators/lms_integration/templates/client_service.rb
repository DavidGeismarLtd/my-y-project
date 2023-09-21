module LearningManagementSystems
  module <%= @lms_name.camelize %>
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        #your client authentication logic here
      end
    end
  end
end