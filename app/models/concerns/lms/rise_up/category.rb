# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for skills
    module Category
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_category, account_id)
          base_attributes = {
            lms_id: lms_category.id,
            account_id:,
            lms_data: lms_category,
            lms_source: 'rise_up'
          }

          existing_category = find_by(lms_id: lms_category.id.to_s, account_id:)

          if existing_category
            existing_category.update_columns(base_attributes)
          else
            new(base_attributes.merge(name: lms_category.name)).save(validate: false)
          end
        end
      end
    end
  end
end
