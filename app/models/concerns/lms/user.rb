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

    def add_to_groups_on_360(sessions = nil)
      if sessions.present?
        # for every sessions checks if there is a group automation on program or session associated
        group_items = sessions_group_items(sessions)
        group_items.uniq.compact.each do |group_item|
          lms_client.add_user_to_group(
            group_item.group._id,
            lms_email,
            {}
          )
        end
      end
    end

    def find_or_create_on_360(user_locale, sessions = nil)
      find_on_360
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'user_not_found'

      create_on_360(user_locale, sessions)
    end

    def create_on_360(user_locale = 'fr', sessions = nil)
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(user_locale, sessions)
      )
      update(
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    rescue Learning360::ApiResponseError => e
      raise e unless e.message == 'unavailableEmails'

      create_on_360_with_alias(user_locale, sessions)
    end

    def create_on_360_with_alias(user_locale = nil, sessions = nil)
      response = lms_client.create_or_invite_user(
        create_or_invite_user_params(
          user_locale,
          sessions
        ).merge!(mail: lms_email_alias)
      )
      update(
        lms_email: lms_email_alias,
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    end

    def create_or_invite_user_params(user_locale = nil, sessions = nil)
      base = {
        mail: lms_email,
        firstName: first_name,
        lastName: last_name,
        sendCredentials: 'true',
        lang: user_locale || account.default_locale || 'fr'
      }

      return base unless sessions

      # sessions can be associated to groups
      group_items = sessions_group_items(sessions)

      return base if group_items.blank?

      # when we create the user we automatically add it to the groups linked to the sessions he selected
      base.merge!(
        groups: group_items_params(group_items)
      )
    end

    # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
    def group_items_params(group_items)
      hash = {}
      count = 0
      group_items.uniq.compact.each do |group_item|
        unless hash.values.include?(group_item.group._id)
          count += 1
          hash[count.to_s] = group_item.group._id
        end
      end
      hash
    end

    def sessions_group_items(sessions)
      items = []
      sessions.each do |session|
        items.push(
          session_group_item(session)
        )
      end
      items.uniq.compact
    end

    def session_group_item(session)
      GroupItem.find_by(
        item_type: 'Session',
        item_id: session.id
      ) || GroupItem.find_by(
        item_type: 'Program',
        item_id: session.program.id
      )
    end
  end
end
