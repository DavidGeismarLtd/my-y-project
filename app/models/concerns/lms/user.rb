module Lms
  module User
    extend ActiveSupport::Concern

    def lms_client
      account.lms_client
    end

    def find_on_360
      response = lms_client.get_user(email)
      update(
        learning_360_id: response&._id
      )
    end

    def find_or_create_on_360
      find_on_360
    rescue Learning360::ApiResponseError => e
      create_on_360 if e.message == 'user_not_found'
    end

    def create_on_360
      response = lms_client.create_or_invite_user(
        mail: email,
        firstName: first_name,
        lastName: last_name,
        sendCredentials: 'true',
        lang: account.global_config.locale
      )
      update(
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    end
  end
end
