module Lms
  module CanvasInstructure
    module Course
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_canvas_instructure(lms_course, account)
          base_attributes = {
            lms_data: lms_course,
            lms_id: lms_course.id,
            lms_name: lms_course.name,
            account_id: account.id
          }
          existing_course = find_by(lms_id: lms_course.id.to_s)
          if existing_course
            existing_course.update!(base_attributes)
          else
            create(base_attributes)
          end
        end
      end
    end
  end
end
