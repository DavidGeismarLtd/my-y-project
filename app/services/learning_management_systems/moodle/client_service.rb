module LearningManagementSystems
  module Moodle
    class ClientService < ApplicationService
      attr_accessor :global_config

      def initialize(global_config:)
        self.global_config = global_config
        super()
      end

      def call
        # first argument should be moodle_api_key
        # second arg is moodle_url
        MoodleRb.new('c2c7f6c75931cabadb0fc22d0d916aba', 'https://yunoo.moodlecloud.com/')
      end
    end
  end
end
