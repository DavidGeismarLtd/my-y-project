# frozen_string_literal: true

# this service is used to create a user on 360Learning
# it takes an existing user and an optional hash of attributes that will override data from user if present
# (useful to add 360Learning specific attributes)
# if the email is unavailable (ApiResponseError unavailableEmails) that means that the user already exists
# in 360Learning on another account so we try to create the user with an alias email (email_alias)
module LearningManagementSystems
  module ThreeSixtyLearning
    class CreateUserService < ApplicationService
      attr_accessor :user, :account, :attributes

      def initialize(user:, attributes: {})
        self.user = user
        self.account = user.account
        self.attributes = attributes
        super()
      end

      def call
        create_on_three_sixty(attributes)
      end

      private

      def create_on_three_sixty(lms_attributes = {})
        response = account.lms_client.create_or_invite_user(
          create_or_invite_user_params(lms_attributes)
        )
        user.update(
          lms_email: lms_attributes[:email] || lms_attributes[:lms_email] || user.lms_email || user.email,
          lms_creation_status: response&.status,
          lms_id: response&._id,
          lms_data: response
        )
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'unavailableEmails'

        create_on_three_sixty_with_alias(lms_attributes)
      end

      def create_on_three_sixty_with_alias(lms_attributes = {})
        create_on_three_sixty(lms_attributes.merge!(email: user.lms_email_alias))
      end

      def create_or_invite_user_params(lms_attributes = {})
        base = {
          mail: lms_attributes[:mail] || lms_attributes[:email] || user.lms_email || user.email,
          firstName: lms_attributes[:firstName] || lms_attributes[:first_name] || user.first_name,
          lastName: lms_attributes[:lastName] || lms_attributes[:last_name] || user.last_name,
          sendCredentials: lms_attributes[:sendCredentials]&.downcase || lms_attributes[:send_credentials]&.downcase || true,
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

        if lms_attributes[:group_id].present?
          group = ::ThreeSixtyLearning::Group.find_by(lms_id: lms_attributes[:group_id])
          if group
            base.merge!(
              groups: ::ThreeSixtyLearning::Group.params_for_lms([group])
            )
          end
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
