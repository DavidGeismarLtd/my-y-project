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
        fetch_training_subscription
        case registration.learning_item_type
        when 'RiseUp::Training', 'RiseUp::SessionGroup'
          if @training_subscription
            {
              progress: @training_subscription.progress,
              score: @training_subscription.score,
              total_time: @training_subscription.totaltime
            }
          else
            {}
          end
        when 'RiseUp::Group'
          {}
        end
      end

      private

      def fetch_training_subscription
        @training_subscription ||= case registration.learning_item_type
                                   when 'RiseUp::Training'
                                     account.lms_client.retrieve_training_subscription(
                                       registration.lms_id
                                     )
                                   when 'RiseUp::SessionGroup'
                                     account.lms_client.retrieve_training_subscriptions({
                                                                                          iduser: registration.user.lms_id,
                                                                                          idtraining: registration.rise_up_session_group.training.lms_id
                                                                                        })&.first
                                   end
      end
    end
  end
end
