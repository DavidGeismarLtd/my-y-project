module LearningManagementSystems
  module RiseUp
    class CreateUserService < ApplicationService
      attr_accessor :user, :account

      MAX_RETRIES = 3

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
        retry_count = 0
        begin
          account.lms_client.create_user(
            user.email,
            rise_up_user_params
          )
        rescue ::RiseUp::ApiResponseError => e
          raise e unless e.message.include?('invalid_request - Username already exists')

          retry_count += 1
          raise e if retry_count >= MAX_RETRIES

          rise_up_user_params[:username] = "#{rise_up_user_params[:username]}_#{retry_count}"
          retry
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
          username: user.email,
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
