# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Resources
    def synchronise_remote_resources_with_transaction!
      ActiveRecord::Base.transaction do
        synchronise_remote_resources!
      end
    end

    def synchronise_remote_resources!
      update(lms_sync_status: 'in_progress')
      begin
        LmsType.namespace_for(lms_type)::SyncService.call(account: self)
      rescue StandardError => e
        # send email if syncronization failrue
        AccountMailer.with(
          email: email,
          human_name: human_name,
          subdomain: @account.subdomain,
          lms_type: @account.lms_type
        ).failure_lms_account_sync.deliver_later
        update(lms_sync_status: 'failed')
        raise e
      end
    end
  end
end
