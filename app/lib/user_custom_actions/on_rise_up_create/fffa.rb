module UserCustomActions
  module OnRiseUpCreate
    class Fffa < ApplicationService
      CUSTOM_FIELD_NAME = 'Club d\'affiliation'.freeze
      def initialize(lms_user, account)
        @lms_user = lms_user
        @account = account
      end

      def call
        # find organization by club number
        # club number is a yunoo custom field associated with the organization
        @account.organizations.with_custom_field(name: CUSTOM_FIELD_NAME, value: @lms_user.club_number).first.tap do |organization|
          if organization
            Rails.logger.info("Found organization with club number #{@lms_user.club_number}: #{organization.id}")
            # create user with organization_id
            Collaborator.create!(
              email: @lms_user.email,
              lms_email: @lms_user.email,
              lms_id: @lms_user.id,
              first_name: @lms_user.first_name,
              last_name: @lms_user.last_name,
              lms_data: @lms_user,
              account: @account,
            )
            # add collaborator to organization
            organization.collaborators << Collaborator.last
            Rails.logger.info("Added collaborator to organization #{organization.id} for user #{@lms_user.email}")
          else
            Rails.logger.error("No organization found with club number #{@lms_user.club_number}")
          end
        end  
      end
    end
  end
end