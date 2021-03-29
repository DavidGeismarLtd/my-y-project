module Lms
  module User
    extend ActiveSupport::Concern

    def lms_client
      account.lms_client
    end

    def find_on_360
      lms_client.get_user(email)
    end

    def create_on_360
      response = lms_client.create_or_invite_user(
        mail: email,
        firstName: first_name,
        lastName: last_name,
        password: SecureRandom.hex,
        sendCredentials: false,
        lang: 'fr'
      )
      update(
        learning_360_creation_status: response&.status,
        learning_360_id: response&._id
      )
    end
  end
end
