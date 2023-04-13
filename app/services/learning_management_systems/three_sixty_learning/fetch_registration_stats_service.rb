module LearningManagementSystems
  module ThreeSixtyLearning
    class FetchRegistrationStatsService < ApplicationService
      attr_accessor :registration, :learning_item

      def initialize(registration:)
        self.registration = registration
        self.learning_item = registration.learning_item
        super()
      end

      def call
        fetch_registration_stats
        case learning_item.type
        when 'ThreeSixtyLearning::Session'
          {
            progress: @registration_stats['progress'],
            total_time: @registration_stats['globalTime'],
            certifications: @registration_stats['certifications']
          }
        when 'ThreeSixtyLearning::PathSession'
          {
            progress: @registration_stats['progress'],
            total_time: @registration_stats['globalTime'],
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

      def fetch_registration_stats
        @registration_stats ||= case learning_item.type
                                when 'ThreeSixtyLearning::Session'
                                  lms_client.get_user_program_session_stats(
                                    session.lms_id,
                                    ERB::Util.url_encode(user.lms_email)
                                  )
                                when 'ThreeSixtyLearning::PathSession'
                                  lms_client.get_user_path_session_stats(
                                    path_session.lms_id,
                                    ERB::Util.url_encode(user.lms_email)
                                  )
                                end
      end
    end
  end
end
