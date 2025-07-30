module UserCustomActions
  module OnRiseUpUpdate
    class Fffa < ApplicationService
      CUSTOM_FIELD_NAME = 'Club d\'affiliation'.freeze
      def initialize(lms_user, account)
        @lms_user = lms_user
        @account = account
      end

      def call
        user = User.find_by(lms_id: @lms_user.id, account_id: @account.id) || User.find_by(email: @lms_user.email, account_id: @account.id)
        if user
          Rails.logger.info("User with LMS ID #{@lms_user.id} already exists, updating information.")
          user.update(
            first_name: @lms_user.first_name,
            last_name: @lms_user.last_name,
            email: @lms_user.email,
            lms_email: @lms_user.email,
            username: @lms_user.username,
            lms_data: @lms_user,
            lms_id: @lms_user.id
          )
        else
          Rails.logger.error("No user found with LMS ID #{@lms_user.id}, cannot update.")
          return
        end
      end
    end
  end
end