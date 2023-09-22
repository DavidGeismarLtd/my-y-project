module LearningManagementSystems
  module <%= name.camelize %>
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
          lms_data: <%= name %>_user,
          lms_id: <%= name %>_user.id,
          lms_email: user.email,
          lms_creation_status: 'user_created'
        )
      end
      private
      def <%= name %>_user
        @<%= name %>_user ||=account.lms_client.create_user(
                        user.email,
                        <%= name %>_user_params
                        )
      end

      def <%= name %>_user_params
        # your params for the api call here
      end
    end
  end
end