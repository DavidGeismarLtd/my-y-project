module LearningManagementSystems
  module RiseUp
    class FindUserService < ApplicationService
      include RiseUpApiRescue
      attr_accessor :user, :account

      def initialize(user:)
        self.account = user.account
        self.user = user
        super()
      end

      # our find user service is robust
      # first we do find by lms_id on riseup
      # if nothing is returned we search_by_email
      # if user is found we update the lms id
      def call
        # raise ::RiseUp::ExpiredTokenError
        handle_rise_up_expired_token(account) do
          find_rise_up_user
        end
        user.update(lms_id: @rise_up_user['id']) if @rise_up_user && user.lms_id.nil?
        @rise_up_user
      rescue ::RiseUp::ExpiredTokenError => e
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
        call
      end

      private

      def find_rise_up_user
        find_by_lms_id_on_riseup if user.lms_id

        find_by_email_on_rise_up if @rise_up_user.nil?
      end

      def find_by_email_on_rise_up
        if user.lms_email.nil?
          user.lms_email = user.email
          user.save(validate: false)
        end
        @rise_up_user = account.lms_client.retrieve_users(email: user.lms_email).first
      end

      def find_by_lms_id_on_riseup
        @rise_up_user = account.lms_client.get_user(user.lms_id)
      rescue ::RiseUp::ApiResponseError => e
        raise e unless e.message.include?('not_found')
      end
    end
  end
end
