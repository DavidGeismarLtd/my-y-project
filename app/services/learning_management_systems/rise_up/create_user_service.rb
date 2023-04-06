module LearningManagementSystems
  module RiseUp
    class CreateUserService < ApplicationService
      include RiseUpApiRescue
      attr_accessor :user, :account, :groups

      def initialize(user:, groups:)
        self.account = user.account
        self.user = user
        self.groups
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

      # TODO: check how to add user to groups on create
      def rise_up_user
        @rise_up_user ||= handle_rise_up_expired_token(account) do
          account.lms_client.create_user(
            user.email,
            rise_up_user_params
          )
        end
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
