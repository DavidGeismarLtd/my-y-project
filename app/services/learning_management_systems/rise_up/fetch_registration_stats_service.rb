module LearningManagementSystems
  module RiseUp
    class FetchRegistrationStatsService < ApplicationService
      attr_accessor :registration, :account

      # returns user
      def initialize(registration:)
        self.registration = registration
        self.account = registration.account
        super()
      end

      def call
        fetch_course_registration
        case registration.learning_item_type
        when 'RiseUp::Training', 'RiseUp::SessionGroup'
          if @course_registration
            {
              progress: @course_registration.progress,
              score: @course_registration.score,
              total_time: @course_registration.totaltime
            }
          else
            {}
          end
        when 'RiseUp::Group'
          {}
        end
      end

      private

      def fetch_course_registration
        @course_registration ||= case registration.learning_item_type
                                   when 'RiseUp::Training'
                                     account.lms_client.retrieve_course_registration(
                                       registration.lms_id
                                     )
                                   when 'RiseUp::SessionGroup'
                                     account.lms_client.retrieve_course_registrations({
                                                                                          iduser: registration.user.lms_id,
                                                                                          idtraining: registration.rise_up_session_group.training.lms_id
                                                                                        })&.first
                                   end
      end
    end
  end
end
