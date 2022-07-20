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

      def where_lms_ids(lms_resource_ids = [])
        where(
          "lms_data -> '_id' ?| array[:lms_resource_ids]",
          lms_resource_ids: lms_resource_ids
        )
      end

      def absent_from_lms(account_id)
        where(
          id: absent_from_lms_ids(account_id)
        )
      end

      def absent_from_lms_ids(account_id)
        where(
          account_id: account_id
        ).map(&:id) -
          where_lms_ids(
            all_lms_ids(account_id)
          ).map(&:id)
      end

      def all_lms_ids(account_id)
        import_from_360(account_id).map(&:_id)
      end

      def find_by_lms_id(lms_resource_id)
        collection = where(
          'lms_data @> ?',
          { _id: lms_resource_id }.to_json
        )
        return collection if lms_resource_id.is_a?(Array)

        collection.first
      end
    end
  end
end
