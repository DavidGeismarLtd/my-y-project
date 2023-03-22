module LearningManagementSystems
  module RiseUp
    class FindUserService < ApplicationService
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
        find_rise_up_user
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
      end

      def find_by_lms_id_on_riseup
        @rise_up_user = account.lms_client.get_user(user.lms_id)
      end
    end
  end
end
