# I stop using attr_accessor because
# You don’t need external write access
# You want to enforce immutability post-initialization
# we are not customer_id Exposing it publicly
# we dont want to Reassigning it after initialization


module Customers
  module AfterCommit
    class CustomActionRunnerService < ApplicationService
      EXPECTED_ACCOUNTS = %w[rise_up_content].freeze
      attr_reader :customer

      def initialize(customer)
        @customer = customer
      end


      # parameterize.underscore.camelize handles unexpected characters and formatting
      # safe_constantize avoids raising if the class doesn't exist
      def call
        # why do we check for customer&.account?
        # Cause the job to fail
        # Trigger Sentry
        # Add noise to your logs

        return unless customer&.account

        account = customer.account
        class_name = "CustomerCustomActions::AfterCreate::#{account.name.parameterize.underscore.camelize}"
        Rails.logger.info("CustomActionRunnerService parametarized account name: #{account.name.parameterize.underscore.camelize} Class name: #{class_name}")
        klass = class_name.safe_constantize
        Rails.logger.info("CustomActionRunnerService for customer #{customer.id} in account #{account.id} #{account.name}")
        if klass
          klass.new(customer).call
        elsif EXPECTED_ACCOUNTS.include?(account.name.parameterize.underscore)
          Rails.logger.info("No custom after_commit action defined for expected account: #{account.name}")
        end
      end
    end
  end
end