module LearningManagementSystems
  module Moodle
    class CreateUserService < ApplicationService
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      # Les mots de passe doivent comporter au moins 1 chiffre(s).
      # Les mots de passe doivent comporter au moins 1 lettre(s) majuscule(s).
      # Les mots de passe doivent comporter au moins 1 caractère(s) spéciaux tels que *, - ou #.
      # check if we should store moodle password in an encrypted way
      def call
        Rails.logger.info "Creating user #{user.email} on Moodle"
        moodle_user = account.lms_client.users.create(
          # should generate a unique username
          username: user.moodle_username,
          firstname: user.first_name,
          lastname: user.last_name,
          email: user.email,
          createpassword: 1
        )
        user.update!(
          lms_data: moodle_user,
          lms_id: moodle_user['id'],
          lms_email: user.email,
          lms_creation_status: 'success'
        )
      end

      private

      def generate_password(length = 10)
        lowercase = ('a'..'z').to_a
        uppercase = ('A'..'Z').to_a
        numbers = ('0'..'9').to_a
        special_chars = ['!', '@', '#', '$', '%', '^', '&', '*', '(', ')', '_', '+', '-', '=']

        password = []
        password << lowercase.sample
        password << uppercase.sample
        password << numbers.sample
        password << special_chars.sample

        (length - 4).times do
          all_chars = lowercase + uppercase + numbers + special_chars
          password << all_chars.sample
        end

        password.shuffle.join
      end
    end
  end
end
