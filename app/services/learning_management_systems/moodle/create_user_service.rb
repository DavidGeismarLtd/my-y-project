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
        moodle_user = account.lms_client.users.create(
          # should generate a unique username
          username: user.moodle_username,
          password: 'password',
          firstname: user.first_name,
          lastname: user.last_name,
          email: user.email
        )
        #  :username => 'brucew',
        # :password => 'password',
        # :firstname => 'Bruce',
        # :lastname => 'Wayne',
        # :email => 'bruce@wayneenterprises.com'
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
