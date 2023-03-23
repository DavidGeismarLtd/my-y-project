module LearningManagementSystems
  module RiseUp
    class FindOrCreateUserService < ApplicationService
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
        binding.pry
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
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
