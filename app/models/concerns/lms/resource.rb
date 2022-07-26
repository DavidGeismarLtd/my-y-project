# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Resource
    extend ActiveSupport::Concern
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
        where(
          account_id: account_id
        ).where.not(
          lms_id: all_lms_remote_ids(account_id)
        )
      end

      def all_lms_remote_ids(account_id)
        @all_lms_remote_ids ||= import_from_360(account_id).map(&:_id)
      end
    end
  end
end
