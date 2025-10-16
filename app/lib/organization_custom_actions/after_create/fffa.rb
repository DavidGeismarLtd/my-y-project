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
        return unless @organization.club_number.present?

        @lms_client.retrieve_all_pages_users({ 'Club d\'affiliation' => @organization.club_number }).each do |user|
          next if user.email.blank? || user.email.downcase == @organization.organization_owner.email.downcase

          payload = {
            'email'      => user.email.downcase,
            'first_name' => user.firstname,
            'last_name'  => user.lastname,
            'lms_id'     => user.id,
            'username'   => user.username
          }.compact

          begin
            Organizations::CreateCollaboratorService.call(@organization, payload)
          rescue Organizations::ExistingCollabatorError
            Rails.logger.info("User #{user.email} already exists in organization #{@organization.name}")
            # Already linked to this organization — safe to skip.
          end
        end
      end
    end
  end
end
