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

        ActiveRecord::Base.transaction do
          # Upsert-ish create to avoid duplicates if we’re called twice for the same LMS user
          collaborator = Collaborator.find_or_initialize_by(
            lms_id:   lms_user.id,
            account:  @account
          )

          collaborator.assign_attributes(
            email:      lms_user.email,
            lms_email:  lms_user.email,
            first_name: lms_user.first_name,
            last_name:  lms_user.last_name,
            lms_data:   lms_user # assuming this serializes; otherwise use lms_user.as_json
          )

          collaborator.save!

          # Associate precisely the collaborator we just saved (no race)
          unless organization.collaborators.exists?(id: collaborator.id)
            organization.collaborators << collaborator
          end

          Rails.logger.info("Added collaborator #{collaborator.id} to organization #{organization.id} for user #{lms_user.email}")
        end
      rescue ActiveRecord::RecordInvalid => e
        Rails.logger.error("Failed to create/attach collaborator for LMS user #{lms_user.id}: #{e.class} #{e.message}")
        raise
      end
    end
  end
end
