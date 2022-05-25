# frozen_string_literal: true

module Lms
  # 360Learning api utilities
  module User
    extend ActiveSupport::Concern

    def lms_client
      account.lms_client
    end

    def find_on_360
      response = lms_client.get_user(lms_email)
      update(
        learning_360_id: response&._id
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

    def find_or_create_on_360(lms_attributes = {}, groups = [])
      find_on_360
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'user_not_found'

      create_on_360(lms_attributes, groups)
    end

    def create_on_360(lms_attributes = {}, groups = [])
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(lms_attributes, groups)
      )
      update(
        lms_email: lms_attributes[:email] || lms_attributes[:lms_email] || lms_email || email,
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'unavailableEmails'

      create_on_360(
        lms_attributes.merge!(lms_email_alias),
        groups
      )
    end

    def create_or_invite_user_params(lms_attributes = {}, groups = [])
      {
        mail: lms_attributes[:mail] ||  lms_attributes[:email] ||  lms_email,
        password: lms_attributes[:password],
        firstName: lms_attributes[:firstName] || lms_attributes[:first_name] || first_name,
        lastName: lms_attributes[:lastName] || lms_attributes[:last_name] || last_name,
        sendCredentials: lms_attributes[:sendCredentials] || lms_attributes[:send_credentials] || true,
        lang: lms_attributes[:lang] || lms_attributes[:language] || lms_attributes[:locale] || account.default_locale || 'fr',
        groups: lms_attributes[:groups] || group_items_params(groups),
        phone: lms_attributes[:phone],
        job: lms_attributes[:job] || lms_attributes[:title],
        organization: lms_attributes[:organization],
        custom: lms_attributes[:additional_information]
      }
    end

    # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
    def group_items_params(groups)
      groups.each_with_object({}).with_index do |(group, hash), index|
        index += 1
        hash[index.to_s] = group._id
      end
    end
  end
end
