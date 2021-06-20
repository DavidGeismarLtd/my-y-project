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

    def find_or_create_on_360(session = nil)
      find_on_360
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'user_not_found'

      create_on_360(session)
    end

    def create_on_360(session = nil)
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(session)
      )
      update(
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'unavailableEmails'

      create_on_360_with_alias(session)
    end

    def create_on_360_with_alias(session = nil)
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(
          session
        ).merge!(mail: lms_email_alias)
      )
      update(
        lms_email: lms_email_alias,
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    end

    def create_or_invite_user_params(session = nil)
      base = {
        mail: lms_email,
        firstName: first_name,
        lastName: last_name,
        sendCredentials: 'true',
        lang: account.global_config.locale || 'fr'
      }

      return base unless session

      group_item = GroupItem.find_by(
        item_type: 'Session',
        item_id: session.id
      ) || GroupItem.find_by(
        item_type: 'Program',
        item_id: session.program.id
      )

      return base unless group_item

      base.merge!({
                    groups: {
                      '0': group_item.group._id
                    }
                  })
    end
  end
end
