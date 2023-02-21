module LearningManagementSystems
  module ThreeSixtyLearning
    class AddUserToGroupsService < ApplicationService
      attr_accessor :user, :account, :groups

      # returns user
      def initialize(user:)
        self.account = user.account
        super()
      end

      def call
        # HACK: until I understand the fucking problem
        # with 360learning api
        (lms_attributes[:values] || []).each do |custom_field|
          account.lms_client.add_custom_field_value(
            lms_attributes[:collection] || 'users',
            lms_attributes[:target_id] || user.lms_id,
            [custom_field]
          )
        end
      end
    end
  end
end
