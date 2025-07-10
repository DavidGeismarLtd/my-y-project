module Lms
  module CanvasInstructure
    module Module
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_canvas_instructure(lms_module, course)
          base_attributes = {
            lms_data: lms_module,
            lms_id: lms_module.id,
            lms_name: lms_module.name,
            account_id: course.account.id,
            course_id: course.id,
            position: lms_module.position
          }
          existing_module = find_by(lms_id: lms_module.id.to_s, course_id: course.id)
          if existing_module
            existing_module.update!(base_attributes)
          else
            create(base_attributes.merge(canvas_instructure_module_translatable_attributes(lms_module, course.account)))
          end
        end

        # we initialize each language with what's sent from LMS
        def canvas_instructure_module_translatable_attributes(lms_module, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_module.name
          end
        end
      end
    end
  end
end
