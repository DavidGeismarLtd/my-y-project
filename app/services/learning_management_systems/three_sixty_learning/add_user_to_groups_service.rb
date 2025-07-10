module LearningManagementSystems
  module ThreeSixtyLearning
    class AddUserToGroupsService < ApplicationService
      attr_accessor :user, :account, :groups

      # returns user
      def initialize(user:, groups:)
        self.account = user.account
        self.user = user
        self.groups = groups
        super()
      end

      def call
        return if groups.blank?

        groups.each do |group|
          account.lms_client.add_user_to_group(
            group._id,
            user.lms_email,
            {}
          )
        end
      end
    end
  end
end
