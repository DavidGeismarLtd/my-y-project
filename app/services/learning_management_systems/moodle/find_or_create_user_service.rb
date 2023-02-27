module LearningManagementSystems
  module Moodle
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      def call
        return user if find_user_on_moodle

        binding.pry
        create_user_on_moodle
      end

      private

      def find_user_on_moodle
        FindUserService.call(user:)
      end

      def create_user_on_moodle
        CreateUserService.call(user:)
      end
    end
  end
end
