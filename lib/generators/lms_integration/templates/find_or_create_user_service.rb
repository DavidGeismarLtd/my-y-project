module LearningManagementSystems
  module <%= name.camelize %>
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      def call
        return user if find_user_on_<%= name %>

        create_user_on_<%= name %>
      end

      private

      def find_user_on_<%= name %>
        FindUserService.call(user:)
      end

      def create_user_on_<%= name %>
        CreateUserService.call(user:)
      end
    end
  end
end
