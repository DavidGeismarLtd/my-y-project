module LearningManagementSystems
  module Moodle
    class FindUserService < ApplicationService
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      # our find user service is robust
      # first we do find by lms_id on moodle
      # if nothing is returned we search_by_email
      # if user is found we update the lms id
      def call
        moodle_user = find_by_lms_id_on_moodle if user.lms_id

        return user if moodle_user

        find_by_email
      end

      private

      def find_by_email
        results = account.lms_client.users.search({
                                                    email: user.email
                                                  })
        return unless results.present?

        moodle_user = results.first
        user.update(lms_id: moodle_user['id'])
        user
      end

      def find_by_lms_id_on_moodle
        account.lms_client.users.show(user.lms_id)
      end
    end
  end
end
