module UserCustomActions
  module OnRiseUpCreate
    class Fffa < ApplicationService
      YUNOO_CUSTOM_FIELD_NAME  = 'club_number'.freeze
      RISE_UP_CUSTOM_FIELD_NAME = "Club d'affiliation".freeze

      def initialize(lms_user_id, account)
        @lms_user_id = lms_user_id
        @account  = account
      end


      def lms_user
        Rails.logger.info("Fetching LMS User: #{@lms_user_id}")
        @lms_user ||= @account.lms_client.get_user(@lms_user_id)
      end

      def call
        # log lms_user
        Rails.logger.info("LMS User: #{lms_user.inspect}")
        Rails.logger.info("Rise Up custom fields: #{lms_user.customfields.inspect}")

        club_number_value = lms_user.customfields
          &.find { |f| f['name'] == RISE_UP_CUSTOM_FIELD_NAME }
          &.dig('value')

        if club_number_value.blank?
          Rails.logger.warn("No '#{RISE_UP_CUSTOM_FIELD_NAME}' value on LMS user #{lms_user.id}")
          return
        end

        organization = @account.organizations
          .find_by_custom_field(name: YUNOO_CUSTOM_FIELD_NAME, value: club_number_value)

        unless organization
          Rails.logger.error("No organization found with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number_value.inspect}")
          return
        end

        Rails.logger.info("Found organization #{organization.id} with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number_value.inspect}")

        add_user_to_organization(organization)
      end


      private

      def add_user_to_organization(organization)
        payload = {
          'email'      => lms_user.email.downcase,
          'first_name' => lms_user.firstname,
          'last_name'  => lms_user.lastname,
          'username'   => lms_user.username,
          'lms_id'     => lms_user.id,
          'lms_data'  => lms_user
        }.compact

        # log payload
        Rails.logger.info("Payload: #{payload.inspect}")

        begin
          Organizations::CreateCollaboratorService.call(organization, payload)
        rescue Organizations::ExistingCollabatorError
          Rails.logger.info("User #{user.email} already exists in organization #{@organization.name}")
          # Already linked to this organization — safe to skip.
        end
      end
    end
  end
end
