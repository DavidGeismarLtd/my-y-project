module LearningManagementSystems
  module CanvasInstructure
    class FindUserService < ApplicationService
      # your code here
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      def call
        if canvas_instructure_user && user.lms_id.nil?
          user.update(
            lms_data: canvas_instructure_user,
            lms_id: canvas_instructure_user.id,
            lms_email: user.email,
            lms_creation_status: 'user_created'
          )
        end

        canvas_instructure_user
      end

      private

      def canvas_instructure_user
        @canvas_instructure_user ||= account.lms_client.list_users(
          account.global_config.default_canvas_instructure_account_id,
          user.lms_email
        ).first
      end
    end
  end
end
