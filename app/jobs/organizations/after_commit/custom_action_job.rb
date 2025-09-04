module Organizations
  module AfterCommit
    class CustomActionJob < ApplicationJob
      queue_as :default
      sidekiq_options retry: false

      def perform(organization_id)
        organization = Organization.find(organization_id)
        account = organization.account
        ActsAsTenant.with_tenant(account) do
          ::Organizations::AfterCommit::CustomActionRunnerService.call(organization)
        end
      rescue => e
        Rails.logger.error("Custom organization action failed for org ID #{organization_id}: #{e.message}")
        Sentry.capture_exception(e)
      end
    end
  end
end