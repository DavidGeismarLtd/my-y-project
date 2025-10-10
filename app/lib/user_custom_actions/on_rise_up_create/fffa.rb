module UserCustomActions
  module OnRiseUpCreate
    class Fffa < ApplicationService
      YUNOO_CUSTOM_FIELD_NAME  = 'club_number'.freeze
      RISE_UP_CUSTOM_FIELD_NAME = "club_d_affiliation".freeze
      CLUB_NUMBER_SEPARATOR     = '|'.freeze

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

        raw_value = lms_user.club_d_affiliation

        if raw_value.blank?
          Rails.logger.warn("No '#{RISE_UP_CUSTOM_FIELD_NAME}' value on LMS user #{lms_user.id}")
          return
        end

        club_numbers = parse_club_numbers(raw_value)
        Rails.logger.info("Parsed #{RISE_UP_CUSTOM_FIELD_NAME}: #{club_numbers.inspect}")

         if club_numbers.empty?
          Rails.logger.warn("After parsing, no valid club numbers found on LMS user #{lms_user.id}")
          return
        end

        club_numbers.each do |club_number|
          organization = @account.organizations
            .find_by_custom_field(name: YUNOO_CUSTOM_FIELD_NAME, value: club_number)

          unless organization
            Rails.logger.error("No organization found with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number.inspect}")
            return
          end

          Rails.logger.info("Found organization #{organization.id} with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number.inspect}")

          add_user_to_organization(organization)
        end
      end


      private


      def parse_club_numbers(value)
        value.to_s
             .split(CLUB_NUMBER_SEPARATOR)
             .map { |s| s.strip.presence }
             .compact
             .uniq
      end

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
          Rails.logger.info("Creating collaborator in organization #{organization.id}")
          Organizations::CreateCollaboratorService.call(organization, payload)
        rescue Organizations::ExistingCollabatorError
          Rails.logger.info("User #{user.email} already exists in organization #{@organization.name}")
          # Already linked to this organization — safe to skip.
        end
      end
    end
  end
end
