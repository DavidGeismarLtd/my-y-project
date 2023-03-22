module LearningManagementSystems
  module RiseUp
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
        rise_up_user = account.lms_client.create_user(
          # should generate a unique username
          "#{user.first_name}_#{user.last_name}",
          {
            email: user.email,
            firstname: user.first_name,
            lastname: user.last_name,
            sendemail: true,
            role: 'user',
            sso: true
          }
        )
        user.update(
          lms_data: rise_up_user,
          lms_id: rise_up_user.id,
          lms_email: user.email,
          lms_creation_status: 'success'
        )
      rescue ::RiseUp::ExpiredTokenError => e
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
        call
      end
    end
  end
end
