module UserCustomActions
  module OnRiseUpUpdate
    class Fffa < ApplicationService
      YUNOO_CUSTOM_FIELD_NAME   = 'club_number'.freeze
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
        Rails.logger.info("LMS User (update): #{lms_user.inspect}")
        Rails.logger.info("Rise Up custom fields (update): #{lms_user.customfields.inspect}")

        # Extract the external club number (string)
        club_number_value = Array(lms_user.customfields)
          .find { |f| f['name'] == RISE_UP_CUSTOM_FIELD_NAME }
          &.dig('value')

        collaborator = find_collaborator
        unless collaborator
          Rails.logger.info("No collaborator found for LMS ID #{lms_user.id} or email #{lms_user.email} in account #{@account.id}; cannot update.")
          return
        end

        ActiveRecord::Base.transaction do
          # Keep collaborator profile up to date
          collaborator.assign_attributes(
            email:      lms_user.email,
            lms_email:  lms_user.email,
            first_name: lms_user.firstname,
            last_name:  lms_user.lastname,
            username:   lms_user.username,
            lms_data:   lms_user,
            lms_id:     lms_user.id,
            account:    @account
          )
          collaborator.save!

          # If we have a club number value, move the collaborator accordingly
          if club_number_value.present?
            target_org = @account.organizations
              .find_by_custom_field(name: YUNOO_CUSTOM_FIELD_NAME, value: club_number_value)

            if target_org
              # Remove from other orgs in this account, then add to the target if not already present
              current_org_ids = collaborator.organizations.where(account_id: @account.id).pluck(:id)
              removed_ids     = current_org_ids - [target_org.id]

              if removed_ids.any?
                Organization.where(id: removed_ids).find_each do |org|
                  org.collaborators.delete(collaborator)  # delete from join; avoids destroying collaborator
                end
                Rails.logger.info("Removed collaborator #{collaborator.id} from orgs #{removed_ids.inspect} in account #{@account.id}")
              end

              unless target_org.collaborators.exists?(id: collaborator.id)
                add_user_to_organization(target_org)
              else
                Rails.logger.info("Collaborator #{collaborator.id} already in organization #{target_org.id}; no change")
              end
            else
              Rails.logger.warn("No organization found with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number_value.inspect} in account #{@account.id}. Leaving org memberships unchanged.")
            end
          else
            Rails.logger.warn("No '#{RISE_UP_CUSTOM_FIELD_NAME}' value on LMS user #{lms_user.id}. Leaving org memberships unchanged.")
          end
        end
      end

      private

      def remove_user_from_organizations(collaborator)
        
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
          Organizations::CreateCollaboratorService.call(organization, payload)
        rescue Organizations::ExistingCollabatorError
          Rails.logger.info("User #{user.email} already exists in organization #{@organization.name}")
          # Already linked to this organization — safe to skip.
        end
      end

      # Prefer matching by (lms_id, account) then fall back to (email, account)
      def find_collaborator
        Collaborator.find_by(lms_id: lms_user.id, account_id: @account.id) ||
          Collaborator.find_by(email: lms_user.email, account_id: @account.id)
      end
    end
  end
end
