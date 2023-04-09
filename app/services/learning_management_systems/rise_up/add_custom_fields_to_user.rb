module LearningManagementSystems
  module RiseUp
    class AddCustomFieldsToUser < ApplicationService
      attr_accessor :user, :account, :custom_fields

      # returns user
      def initialize(user:, custom_fields: {})
        self.user = user
        self.account = user.account
        self.custom_fields = custom_fields
        super()
      end

      def call
        account.lms_client.update_user(
          user.lms_id,
          custom_fields
        )
      end
    end
  end
end
