module LearningManagementSystems
  module RiseUp
    class FindOrCreateUserService < ApplicationService
      include ServiceWithRescue
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      def call
        return user if find_user_on_riseup

        create_user_on_riseup
      rescue ::RiseUp::ExpiredTokenError => e
        handle_expired_token_error
        call
      end

      private

      def find_user_on_riseup
        FindUserService.call(user:)
      end

      def create_user_on_riseup
        CreateUserService.call(user:)
      end
    end
  end
end
