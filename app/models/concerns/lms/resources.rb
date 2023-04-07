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
      LmsType.namespace_for(account.lms_type)::SyncService.call(account: self)
    end
  end
end
