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
            create_modules(existing_course, account)
          else
            course = new(base_attributes)
            course.save!
            create_modules(course, account)
          end
        end

        def create_modules(course, account)
          account.lms_client.retrieve_modules(course.lms_id).each do |lms_module|
            ::CanvasInstructure::Module.upsert_from_canvas_instructure(lms_module, course)
          end
        end
      end
    end
  end
end
