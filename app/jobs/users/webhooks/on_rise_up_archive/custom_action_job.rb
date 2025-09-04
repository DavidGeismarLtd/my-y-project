module Users
  module Webhooks
    module OnRiseUpArchive
      class CustomActionJob < ApplicationJob
        queue_as :default
        sidekiq_options retry: false

        def perform(lms_user_id, account_id)
          account = Account.find(account_id)
          ActsAsTenant.with_tenant(account) do
            ::Users::Webhooks::OnRiseUpArchive::CustomActionRunnerService.call(lms_user_id, account)
          end
        rescue => e
          Rails.logger.error("Custom user action failed for LMS User ID #{lms_user_id}: #{e.message}")
          Sentry.capture_exception(e)
        end
      end
    end
  end
end
