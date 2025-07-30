module Organizations
  module AfterCommit
    class CustomActionJob < ApplicationJob
      queue_as :default
      sidekiq_options retry: false

      def perform(organization_id)
        ::Organizations::AfterCommit::CustomActionRunnerService.call(organization_id)
      rescue => e
        Rails.logger.error("Custom organization action failed for org ID #{organization_id}: #{e.message}")
        Sentry.capture_exception(e)
      end
    end
  end
end