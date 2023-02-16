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
        MoodleRb.new('8e866ce2ed195575b1e11a77808ff28f', 'https://sandbox.moodledemo.net/')
      end
    end
  end
end