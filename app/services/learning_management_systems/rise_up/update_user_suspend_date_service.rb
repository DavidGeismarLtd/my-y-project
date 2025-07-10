module LearningManagementSystems
  module RiseUp
    class UpdateUserSuspendDateService < ApplicationService
      attr_accessor :user, :account, :product_access_period_in_days, :activation_date

      def initialize(user:, product_access_period_in_days:, activation_date: nil)
        self.user = user
        self.account = user.account
        self.product_access_period_in_days = product_access_period_in_days
        self.activation_date = activation_date
      end

      def call
        # Do nothing if the existing suspension date is already
        # greater than or equal to the new suspension date
        return if user.lms_suspension_date.present? &&
                  user.lms_suspension_date >= new_suspension_date

        # Otherwise, update user on the LMS
        rise_up_user = update_rise_up_user
        # Update our own record with the date returned by LMS
        user.update(lms_suspension_date: rise_up_user.suspenddate)
      end

      private

      def update_rise_up_user
        account.lms_client.update_user(user.lms_id, suspension_date_params)
      end

      # Returns the params hash expected by the LMS client
      # (including the correctly formatted date/time string)
      def suspension_date_params
        { suspenddate: suspension_date }
      end

      # Converts the new suspension date to the required format: "YYYY-MM-DD HH:MM:SS"
      def suspension_date
        new_suspension_date.strftime('%Y-%m-%d %H:%M:%S')
      end

      def starting_date
        activation_date || Time.current
      end

      # Computes the new suspension date as a DateTime
      def new_suspension_date
        starting_date + product_access_period_in_days.days
      end
    end
  end
end
