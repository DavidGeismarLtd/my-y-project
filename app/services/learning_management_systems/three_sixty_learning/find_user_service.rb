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
        if user.lms_email.nil?
          user.lms_email = user.email
          user.save(validate: false)
        end
        response = account.lms_client.get_user(user.lms_email)
        if user.lms_id.nil?
          user.update(
            lms_id: response&._id
          )
        end
        user
      end
    end
  end
end
