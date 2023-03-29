# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for skills
    module Category
      extend ActiveSupport::Concern
      class_methods do
        def create_or_update_from_rise_up(lms_category, account_id)
          binding.pry
          find_by_lms_id_and_upsert(
            lms_category.id,
            lms_data: lms_category,
            account_id:,
            name: lms_category.name,
            lms_source: 'rise_up'
          )
        end
      end
    end
  end
end
