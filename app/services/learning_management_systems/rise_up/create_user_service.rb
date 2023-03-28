module LearningManagementSystems
  module RiseUp
    class CreateUserService < ApplicationService
      include ServiceWithRescue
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
        user.update(
          lms_data: rise_up_user,
          lms_id: rise_up_user.id,
          lms_email: user.email,
          lms_creation_status: 'user_created'
        )
      end

      def rise_up_user
        @rise_up_user ||= account.lms_client.create_user(
          user.email,
          rise_up_user_params
        )
      rescue ::RiseUp::ExpiredTokenError => e
        handle_expired_token_error
        rise_up_user
      end

      def rise_up_user_params
        base_params = rise_up_user_base_params
        if account.global_config.rise_up_partner_id.present?
          base_params.merge!({ idpartner: account.global_config.rise_up_partner_id })
        end

        base_params
      end

      def rise_up_user_base_params
        {
          email: user.email,
          firstname: user.first_name,
          lastname: user.last_name,
          sendemail: true,
          role: 'user',
          sso: true
        }
      end
    end
  end
end
