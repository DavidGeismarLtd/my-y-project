module Lms
  module RiseUp
    module CustomField
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_custom_field, account)
          upsert(
            {
              lms_id: lms_custom_field.id,
              lms_data: lms_custom_field,
              lms_name: lms_custom_field.name,
              account_id: account.id,
              name: lms_custom_field.name
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
