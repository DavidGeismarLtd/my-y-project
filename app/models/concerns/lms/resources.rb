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
        update(lms_sync_status: 'failed')
        raise e
      end
    end
  end
end
