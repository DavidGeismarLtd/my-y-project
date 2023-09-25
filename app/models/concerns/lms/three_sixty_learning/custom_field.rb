module Lms
  module ThreeSixtyLearning
    module CustomField
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_custom_field(_id)
      end
      class_methods do
        def import_from_360(account_id = nil)
          ActsAsTenant.current_tenant = tenant(account_id) if account_id

          ActsAsTenant
            .current_tenant
            .lms_client
            .list_custom_fields
        end

        def upsert_from_360(lms_custom_field, account)
          upsert(
            {
              lms_id: lms_custom_field._id,
              lms_data: lms_custom_field,
              account_id: account.id,
              lms_name: lms_custom_field.name
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
