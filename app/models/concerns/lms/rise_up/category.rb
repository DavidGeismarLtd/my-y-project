# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for skills
    module Category
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_category, account_id)
          category = find_by(lms_id:, account_id:)
          base_attributes = {
            lms_id: lms_category.id,
            account_id:,
            lms_source: 'rise_up'
          }
          return new(base_attributes.merge(name: lms_category.name)).save(validate: false) unless category

          category.assign_attributes(base_attributes)
          category.save(validate: false)
        end
      end
    end
  end
end
