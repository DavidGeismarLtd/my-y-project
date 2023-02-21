module LearningManagementSystems
  module Moodle
    class CreateUserService < ApplicationService
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      def call
        binding.pry
        moodle_user = account.lms_client.users.create(
          username: user.full_name,
          # password: 'password',
          firstname: user.first_name,
          lastname: user.last_name,
          email: user.email
        )
        binding.pry
        user.update(
          lms_data: moodle_user,
          lms_id: moodle_user['id'],
          lms_email: user.email,
          lms_creation_status: 'success'
        )
        binding.pry
      end
    end
  end
end
