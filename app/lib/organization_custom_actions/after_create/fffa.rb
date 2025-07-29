module OrganizationCustomActions
  module AfterCreate
    class Fffa < ApplicationService
      CUSTOM_FIELD_NAME = 'Club d\'affiliation'.freeze
      def initialize(organization)
        @organization = organization
        @account = organization.account
        @lms_client = @account.lms_client
      end

      def call
        @lms_client.retrieve_users({ CUSTOM_FIELD_NAME => @organization.club_number }).each do |user|
          next if user['email'].blank? || user['email'].downcase == @organization.organization_owner.email.downcase

          collaborator = @organization.collaborators.find_or_initialize_by(email: user['email'].downcase)
          collaborator.first_name = user['first_name']
          collaborator.last_name = user['last_name']
          collaborator.save!
        end
      end
    end
  end
end