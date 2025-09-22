module Customers
  module AfterCommit
    class CustomActionJob < ApplicationJob
      queue_as :default
      sidekiq_options retry: false

      def perform(customer_id)
        customer = Customer.find(customer_id)
        account = customer.account
        Rails.logger.info("CustomActionJob for customer #{customer_id} in account #{account.id} #{account.name}")
        ActsAsTenant.with_tenant(account) do
          ::Customers::AfterCommit::CustomActionRunnerService.call(customer)
        end
      rescue => e
        Rails.logger.error("Custom Customer action failed for org ID #{customer_id}: #{e.message}")
        Sentry.capture_exception(e)
      end
    end
  end
end