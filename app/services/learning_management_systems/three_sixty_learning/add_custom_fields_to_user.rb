module LearningManagementSystems
  module ThreeSixtyLearning
    class AddCustomFieldsToUser < ApplicationService
      attr_accessor :user, :account, :attributes

      # returns user
      def initialize(user:, attributes: {})
        self.user = user
        self.account = user.account
        self.attributes = attributes
        super()
      end

      def call
        # HACK: until I understand the fucking problem
        # with 360learning api
        (attributes[:values] || []).each do |custom_field|
          account.lms_client.add_custom_field_value(
            attributes[:collection] || 'users',
            attributes[:target_id] || user.lms_id,
            [custom_field]
          )
        end
      end
    end
  end
end
