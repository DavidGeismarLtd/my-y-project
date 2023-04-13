module LearningManagementSystems
  module RiseUp
    class FetchRegistrationStatsService < ApplicationService
      attr_accessor :registration

      # returns user
      def initialize(registration:)
        self.registration = registration
        super()
      end

      def call
        if learning_item.is_a?(RiseUp::Training) || learning_item.is_a?(RiseUp::SessionGroup)
          response = lms_client.retrieve_training_subscription(
            registration.lms_id
          )
          {
            progress: registration.lms_data['progress'],
            score: registration.lms_data['score'],
            total_time: registration.lms_data['totaltime']
          }
        else
          {}
        end
      end
    end
  end
end
