# frozen_string_literal: true

module LearningManagementSystems
  module ThreeSixtyLearning
    # 360Learning api utilities
    module User
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_user(lms_id)
      end

      def lms_client
        account.lms_client
      end

      def find_on_360
        raise 'no email or lms_email provided' if email.nil? && lms_email.nil?

        if lms_email.nil?
          self.lms_email = email
          save(validate: false)
        end
        response = lms_client.get_user(lms_email)
        update(
          lms_id: response&._id
        )
      end

      def add_to_groups_on_360(groups = [])
        return if groups.blank?

        groups.each do |group|
          lms_client.add_user_to_group(
            group._id,
            lms_email,
            {}
          )
        end
      end

      def add_custom_fields_on_lms(lms_attributes = {})
        # HACK: until I understand the fucking problem
        # with 360learning api
        (lms_attributes[:values] || []).each do |custom_field|
          lms_client.add_custom_field_value(
            lms_attributes[:collection] || 'users',
            lms_attributes[:target_id] || lms_id,
            [custom_field]
          )
        end
      end

      def update_on_lms(lms_attributes = {})
        lms_client.update_user(
          lms_attributes
        )
      end

      def find_or_create_on_360(lms_attributes = {})
        find_on_360
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'user_not_found'

        create_on_360(lms_attributes)
      end

      def create_on_360(lms_attributes = {})
        response = lms_client.create_or_invite_user(
          create_or_invite_user_params(lms_attributes)
        )
        update(
          lms_email: lms_attributes[:email] || lms_attributes[:lms_email] || lms_email || email,
          lms_creation_status: response&.status,
          lms_id: response&._id
        )
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'unavailableEmails'

        create_on_360(
          lms_attributes.merge!(mail: lms_email_alias)
        )
      end

      def create_or_invite_user_params(lms_attributes = {})
        base = {
          mail: lms_attributes[:mail] || lms_attributes[:email] || lms_email,
          firstName: lms_attributes[:firstName] || lms_attributes[:first_name] || first_name,
          lastName: lms_attributes[:lastName] || lms_attributes[:last_name] || last_name,
          sendCredentials: lms_attributes[:sendCredentials] || lms_attributes[:send_credentials] || true,
          lang: lms_attributes[:lang] || lms_attributes[:language] || lms_attributes[:locale] || account.default_locale || 'fr',
          phone: lms_attributes[:phone],
          job: lms_attributes[:job] || lms_attributes[:title],
          organization: lms_attributes[:organization],
          custom: lms_attributes[:additional_information] || lms_attributes[:custom]
        }

        if lms_attributes[:password].present?
          base.merge!(
            password: lms_attributes[:password]
          )
        end

        if lms_attributes[:groups].present?
          base.merge!(
            groups: lms_attributes[:groups]
          )
        end

        base
      end
    end
  end
end
