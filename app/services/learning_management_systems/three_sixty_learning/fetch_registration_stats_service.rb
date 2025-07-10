module LearningManagementSystems
  module ThreeSixtyLearning
    class FetchRegistrationStatsService < ApplicationService
      include ActionView::Helpers::DateHelper
      attr_accessor :registration, :account, :user, :learning_item

      def initialize(registration:)
        self.registration = registration
        self.account = registration.account
        self.user = registration.user
        self.learning_item = registration.learning_item
        super()
      end

      def call
        fetch_registration_stats
        case registration.learning_item_type
        when 'ThreeSixtyLearning::Session'
          {
            progress: @registration_stats['progress'],
            total_time: human_readable_duration(@registration_stats['globalTime']),
            certifications: @registration_stats['certifications']
          }
        when 'ThreeSixtyLearning::PathSession'
          {
            progress: @registration_stats['progress'],
            total_time: human_readable_duration(@registration_stats['globalTime']),
            score: @registration_stats['score'],
            status: @registration_stats['status'],
            completed_at: @registration_stats['completedAt'],
            result: @registration_stats['result']
          }
        else
          {}
        end
      end

      private

      def human_readable_duration(duration_in_milliseconds)
        if duration_in_milliseconds
          return distance_of_time_in_words(0, duration_in_milliseconds / 1000.0,
                                           include_seconds: true)
        end

        0
      end

      def fetch_registration_stats
        @registration_stats ||= case registration.learning_item_type
                                when 'ThreeSixtyLearning::Session'
                                  fetch_user_program_session_stats
                                when 'ThreeSixtyLearning::PathSession'
                                  fetch_user_path_session_stats
                                end
      end

      def fetch_user_path_session_stats
        account.lms_client.retrieve_user_path_session_stats(
          learning_item.lms_id,
          ERB::Util.url_encode(user.lms_email)
        )
      end

      def fetch_user_program_session_stats
        account.lms_client.get_user_program_session_stats(
          learning_item.lms_id,
          ERB::Util.url_encode(user.lms_email)
        )
      end
    end
  end
end
