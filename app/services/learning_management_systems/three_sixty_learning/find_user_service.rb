module LearningManagementSystems
  module ThreeSixtyLearning
    class FindUserService < ApplicationService
      attr_accessor :user, :account

      # returns user
      def initialize(user:)
        self.user = user
        self.account = user.account
        super()
      end

      def call
        raise 'no email or lms_email provided' if user.email.nil? && user.lms_email.nil?

        if user.lms_email.nil?
          user.lms_email = email
          user.save(validate: false)
        end
        response = account.lms_client.get_user(user.lms_email)
        user.update(
          lms_id: response&._id
        )
        user
      end
    end
  end
end
