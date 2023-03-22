module Lms
  module RiseUp
    module CustomField
      extend ActiveSupport::Concern

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_custom_field(_id)
      # end
      class_methods do
        # def import_from_360(account_id = nil)
        #   ActsAsTenant.current_tenant = tenant(account_id) if account_id
        #
        #   ActsAsTenant
        #     .current_tenant
        #     .lms_client
        #     .list_custom_fields
        # end

        def create_or_update_from_rise_up(lms_custom_field, account_id)
          find_by_lms_id_and_upsert(
            lms_custom_field.id,
            lms_data: lms_custom_field,
            account_id:,
            name: lms_custom_field.name
          )
        end

        def find_by_lms_id_and_upsert(lms_id, attributes = {})
          custom_field = find_by(
            lms_id:,
            account_id: attributes[:account_id]
          )
          unless custom_field
            return create!(
              attributes.merge(
                lms_id:
              )
            )
          end
          custom_field.update!(
            attributes
          )
          custom_field
        end
      end
    end
  end
end
