# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Resource
    extend ActiveSupport::Concern
    class ExceededResourceRemoteIdsLimit < StandardError; end
    PROCESSABLE_LMS_REMOTE_IDS_LIMIT = 300
    class_methods do
      def tenant(account_id)
        return Account.find(account_id) if account_id

        ActsAsTenant.current_tenant
      end

      def learning_company_id
        ActsAsTenant
          .current_tenant
          .global_config
          .learning_company_id
      end

      def absent_from_lms(account_id)
        remote_ids = all_lms_remote_ids(account_id)
        if remote_ids.count > PROCESSABLE_LMS_REMOTE_IDS_LIMIT
          raise ExceededResourceRemoteIdsLimit, "#{self.class} : #{remote_ids.count} ids received"
        end

        where(
          account_id: account_id
        ).where.not(
          lms_id: remote_ids
        )
      end

      def all_lms_remote_ids(account_id)
        @all_lms_remote_ids ||= import_from_360(account_id).map(&:_id)
      end
    end
  end
end
