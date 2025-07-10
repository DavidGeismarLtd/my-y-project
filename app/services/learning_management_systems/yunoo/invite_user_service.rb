module LearningManagementSystems
  module Yunoo
    class InviteUserService < ApplicationService
      attr_accessor :user

      def initialize(user:)
        self.user = user
        super()
      end

      # TODO: check how to add user to groups
      def call
        return if user.invitation_accepted_at

        user.invite!
      end
    end
  end
end
