module LearningManagementSystems
  module Moodle
    class CreateUserService < ApplicationService
      attr_accessor :user, :groups, :locale, :payment_transaction, :account

      def initialize(user:,)
        self.user = user
        super()
      end
      def call
        moodle_user = account.moodle_client.users.create(
          username: user.full_name,
          # password: 'password',
          firstname: user.first_name,
          lastname: user.last_name,
          email: user.email
        )
        user.update(
          lms_data: moodle_user,
          lms_id: moodle_user['id'],
          lms_email: user.email,
          lms_creation_status: 'success'
        )
      end
    end
  end
end 
