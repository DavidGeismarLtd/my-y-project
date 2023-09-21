module LearningManagementSystems
  module <%= @lms_name.camelize %>
    class CreateUserService < ApplicationService
      # your code here
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end
      def call
        user.update(
          lms_data: <%= @lms_name %>_user,
          lms_id: <%= @lms_name %>_user.id,
          lms_email: user.email,
          lms_creation_status: 'user_created'
        )
      end
      private
      def <%= @lms_name %>_user
        @<%= @lms_name %>_user ||=account.lms_client.create_user(
                        user.email,
                        <%= @lms_name %>_user_params
                        )
      end

      def <%= @lms_name %>_user_params
        # your params for the api call here
      end
    end
  end
end