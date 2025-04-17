module LearningManagementSystems
  module RiseUp
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :account, :groups, :user_activation_date

      def initialize(user:, groups: [], user_activation_date: nil)
        self.account = user.account
        self.user = user
        self.groups = groups
        self.user_activation_date = user_activation_date
        super()
      end

      # TODO: check how to add user to groups
      def call
        find_user_on_riseup

        create_user_on_riseup unless @rise_up_user

        add_user_to_groups if groups.present?

        user
      end

      private

      def add_user_to_groups
        AddUserToGroupsService.call(user:, groups:)
      end

      def find_user_on_riseup
        @rise_up_user ||= FindUserService.call(user:)
      end

      def create_user_on_riseup
        CreateUserService.call(user:, user_activation_date:)
      end
    end
  end
end
