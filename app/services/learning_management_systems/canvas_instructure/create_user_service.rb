module LearningManagementSystems
  module CanvasInstructure
    class CreateUserService < ApplicationService
      # your code here
      attr_accessor :user, :account, :locale

      def initialize(user:, locale:)
        self.account = user.account
        self.locale = locale
        self.user = user
        super()
      end

      def call
        user.update(
          lms_data: canvas_instructure_user,
          lms_id: canvas_instructure_user.id,
          lms_email: user.email,
          lms_creation_status: 'user_created'
        )
      end

      private

      def canvas_instructure_user
        @canvas_instructure_user ||= account.lms_client.create_user(
          account.global_config.default_canvas_instructure_account_id,
          canvas_instructure_user_params
        )
      end

      def canvas_instructure_user_params
        {

          destination: account.canvas_instructure_base_url,
          user: {
            name: user.full_name,
            short_name: user.full_name,
            locale:,
            timezone: Time.zone.name
            # skip_registration: true,
          },
          pseudonym: {
            # skip_registration: true,
            unique_id: user.email,
            send_confirmation: true
            # password: SecureRandom.hex(8)
          }
        }
      end
    end
  end
end
