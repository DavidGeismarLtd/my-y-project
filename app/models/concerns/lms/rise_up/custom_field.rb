module Lms
  module RiseUp
    module CustomField
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_custom_field, account_id)
          upsert(
            {
              lms_id: lms_custom_field.id,
              lms_data: lms_custom_field,
              account_id:,
              name: lms_custom_field.name
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
