# https://canvas.instructure.com/doc/api/courses.html#method.courses.user_progress
module LearningManagementSystems
  module CanvasInstructure
    # class FetchRegistrationStatsService < ApplicationService
    #   include ActionView::Helpers::DateHelper
    #   attr_accessor :registration, :account, :user, :learning_item

    #   def initialize(registration:)
    #     self.registration = registration
    #     self.account = registration.account
    #     self.user = registration.user
    #     self.learning_item = registration.learning_item
    #     super()
    #   end

    #   def call
    #     fetch_registration_stats
    #     {
    #       progress: @registration_stats['progress'],
    #       total_time: human_readable_duration(@registration_stats['globalTime']),
    #       score: @registration_stats['score'],
    #       status: @registration_stats['status'],
    #       completed_at: @registration_stats['completedAt'],
    #       result: @registration_stats['result']
    #     }
    #   end

    #   private

    #   def fetch_registration_stats
    #     # @registration_stats ||= # method to fetch registration stats
    #   end
    # end
  end
end
