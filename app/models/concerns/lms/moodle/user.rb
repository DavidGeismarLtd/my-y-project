# frozen_string_literal: true

module LearningManagementSystems
  module Moodle
    # 360Learning api utilities
    module User
      extend ActiveSupport::Concern

      def retrieve_from_moodle
        account
          .lms_client
          .show(lms_id)
      end

      def lms_client
        account.lms_client
      end

      def find_on_moodle
        raise 'no email or lms_email provided' if email.nil? && lms_email.nil?

        if lms_email.nil?
          self.lms_email = email
          save(validate: false)
        end
        response = lms_client.search(email: user.lms_email)
        update(
          lms_id: response['id']
        )
      end

      def find_or_create_on_moodle(lms_attributes = {})
        find_on_moodle
      rescue  MoodleRb::MoodleError => e
        # TODO: check correct error message
        raise e unless e.message == 'user_not_found'

        create_on_moodle(lms_attributes)
      end

      def create_on_moodle(lms_attributes = {})
        response = lms_client.users.create(
          create_user_params(lms_attributes)
        )
        update(
          lms_email: response['email'],
          lms_creation_status: 'success',
          lms_id: response['id']
        )
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'unavailableEmails'

        create_on_360(
          lms_attributes.merge!(mail: lms_email_alias)
        )
      end

      def create_user_params(lms_attributes = {})
        {
          username: lms_attributes[:username],
          password: lms_attributes[:password],
          firstname: lms_attributes[:firstname],
          lastname: lms_attributes[:lastname],
          email: lms_attributes[:email]
        }
      end
    end
  end
end
