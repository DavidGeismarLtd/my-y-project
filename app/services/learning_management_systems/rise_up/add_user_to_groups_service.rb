module LearningManagementSystems
  module RiseUp
    class AddUserToGroupsService < ApplicationService
      attr_accessor :user, :account, :groups

      # returns user
      def initialize(user:, groups:)
        self.account = user.account
        self.groups = groups
        super()
      end

      def call
        return if groups.blank?

        groups.each do |group|
          account.lms_client.register_users_to_group(
            group.lms_id,
            [
              {
                id: user.id
              }
            ]
          )
        end
      end
    end
  end
end
