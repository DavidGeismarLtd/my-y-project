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
      if groups.present?
        groups.each do |group|
          lms_client.add_user_to_group(
            group._id,
            lms_email,
            {}
          )
        end
      end
    end

    def find_or_create_on_360(user_locale, groups = [])
      find_on_360
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'user_not_found'

      create_on_360(user_locale, groups)
    end

    def create_on_360(user_locale = 'fr', groups = [])
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(user_locale, groups)
      )
      update(
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'unavailableEmails'

      create_on_360_with_alias(user_locale, groups)
    end

    def create_on_360_with_alias(user_locale = nil, groups = [])
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(
          user_locale,
          groups
        ).merge!(mail: lms_email_alias)
      )
      update(
        lms_email: lms_email_alias,
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    end

    def create_or_invite_user_params(user_locale = nil, groups = [])
      base = {
        mail: lms_email,
        firstName: first_name,
        lastName: last_name,
        sendCredentials: 'true',
        lang: user_locale || account.default_locale || 'fr'
      }

      return base unless groups.present?

      base.merge!(
        groups: group_items_params(group_items)
      )
    end

    # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
    def group_items_params(groups)
      hash = {}
      count = 0
      groups.each do |group|
        unless hash.values.include?(group._id)
          count += 1
          hash[count.to_s] = group._id
        end
      end
      hash
    end
  end
end
