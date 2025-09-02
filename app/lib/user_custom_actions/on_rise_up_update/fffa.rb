module UserCustomActions
  module OnRiseUpUpdate
    class Fffa < ApplicationService
      YUNOO_CUSTOM_FIELD_NAME   = 'club_number'.freeze
      RISE_UP_CUSTOM_FIELD_NAME = "Club d'affiliation".freeze

      def initialize(lms_user_id, account)
        @lms_user_id = lms_user_id
        @account     = account
      end

      def lms_user
        Rails.logger.info("Fetching LMS User: #{@lms_user_id}")
        @lms_user ||= @account.lms_client.get_user(@lms_user_id)
      end

      def call
        Rails.logger.info("LMS User (update): #{lms_user.inspect}")
        Rails.logger.info("Rise Up custom fields (update): #{lms_user.customfields.inspect}")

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

          # No club number from LMS → nothing to switch
          unless club_number_value.present?
            Rails.logger.warn("No '#{RISE_UP_CUSTOM_FIELD_NAME}' value on LMS user #{lms_user.id}. Leaving org memberships unchanged.")
            return
          end

          # Current orgs for this account and their current club_number custom field values
          current_orgs = collaborator.organizations.where(account_id: @account.id).to_a
          current_values = current_orgs.map { |o| safe_cf_value(o, YUNOO_CUSTOM_FIELD_NAME) }.compact

          if current_values.include?(club_number_value)
            Rails.logger.info(
              "Organization switch skipped: LMS club_number=#{club_number_value.inspect} " \
              "already matches collaborator's current org custom field(s) #{current_values.uniq.inspect}."
            )
            return
          end

          # Resolve target org by the requested club_number
          target_org = @account.organizations
                               .find_by_custom_field(name: YUNOO_CUSTOM_FIELD_NAME, value: club_number_value)

          unless target_org
            Rails.logger.warn("No organization found with #{YUNOO_CUSTOM_FIELD_NAME}=#{club_number_value.inspect} in account #{@account.id}. Leaving org memberships unchanged.")
            return
          end

          # If already in target (but value check above says mismatch, this is unlikely), still ensure memberships are correct
          unless target_org.collaborators.exists?(id: collaborator.id)
            # Remove from other orgs in this account, then add to the target
            remove_user_from_organizations(collaborator, except_org_id: target_org.id)
            add_user_to_organization(target_org)
            Rails.logger.info("Moved collaborator #{collaborator.id} to organization #{target_org.id} for club_number=#{club_number_value.inspect}")
          else
            # Already in target org; still remove any extra orgs if present
            remove_user_from_organizations(collaborator, except_org_id: target_org.id)
            Rails.logger.info("Collaborator #{collaborator.id} already in organization #{target_org.id}; cleaned up extra org memberships if any.")
          end
        end
      end

      private

      # Read a custom field safely via the dynamic reader
      def safe_cf_value(entity, key)
        normalized = entity.class.normalize_cf_key(key)
        entity.public_send(normalized) if entity.respond_to?(normalized)
      rescue => e
        Rails.logger.warn("Failed to read custom field #{key.inspect} on #{entity.class}(id=#{entity.id}): #{e.class} #{e.message}")
        nil
      end

      def remove_user_from_organizations(collaborator, except_org_id: nil)
        scope = collaborator.organizations.where(account_id: @account.id)
        scope = scope.where.not(id: except_org_id) if except_org_id
        scope.find_each { |org| org.collaborators.delete(collaborator) } # delete from HABTM/through join
      end

      def add_user_to_organization(organization)
        payload = {
          'email'      => lms_user.email.to_s.downcase,
          'first_name' => lms_user.firstname,
          'last_name'  => lms_user.lastname,
          'username'   => lms_user.username,
          'lms_id'     => lms_user.id,
          'lms_data'   => lms_user
        }.compact

        Rails.logger.info("Create-collaborator payload for org #{organization.id}: #{payload.inspect}")

        begin
          Organizations::CreateCollaboratorService.call(organization, payload)
        rescue Organizations::ExistingCollabatorError
          Rails.logger.info("User #{payload['email']} already exists in organization #{organization.name}")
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
