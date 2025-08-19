module Users
  module Webhooks
    module OnRiseUpUpdate
      class CustomActionJob < ApplicationJob
        queue_as :default
        sidekiq_options retry: false

        def perform(lms_user, account_id)
          account = Account.find(account_id)
          ::Users::Webhooks::OnRiseUpUpdate::CustomActionRunnerService.call(lms_user, account)
        rescue => e
          Rails.logger.error("Custom user action failed for LMS User ID #{lms_user["id"]}: #{e.message}")
          Sentry.capture_exception(e)
        end
      end
    end
  end
end
