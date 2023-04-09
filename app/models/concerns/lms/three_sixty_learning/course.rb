# frozen_string_literal: true

module Lms
  module ThreeSixtyLearning
    # import/sync methods for groups
    module Course
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_course(_id)
      end

      class_methods do
        def upsert_from_360(lms_course, account_id)
          base_attributes = {
            lms_data: lms_course,
            lms_id: lms_course._id
          }
          existing_course = find_by(lms_id: lms_course._id, account_id:)
          if existing_course
            existing_course.update!(base_atttributes)
          else
            create(base_attributes.merge(yunoo_title: lms_course.name))
          end
        end
      end
    end
  end
end
