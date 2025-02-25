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
          existing_course = find_by(lms_id: lms_course.id.to_s, account_id: account.id)
          if existing_course
            #   destroy_diff_sections(existing_course, account)
            destroy_diff_modules(existing_course, account)
            existing_course.update!(base_attributes)
            create_modules(existing_course, account)
            create_sections(existing_course, account)
          else
            course = new(base_attributes)
            course.save!
            create_modules(course, account)
            create_sections(course, account)
          end
        end

        def create_sections(course, account)
          account.lms_client.retrieve_sections(course.lms_id).each do |lms_section|
            ::CanvasInstructure::Section.upsert_from_canvas_instructure(lms_section, account)
          end
        end

        def create_modules(course, account)
          modules_from_course(course, account).each do |lms_module|
            ::CanvasInstructure::Module.upsert_from_canvas_instructure(lms_module, course)
          end
        end

        private

        def modules_from_course(course, account)
          @modules_from_course ||= account.lms_client.retrieve_modules(course.lms_id)
        end

        def destroy_diff_modules(course, account)
          puts "--------destroying diff modules for course #{course.lms_id}----------"
          module_ids_to_destroy = course.modules.map(&:lms_id) - modules_from_course(course, account).map(&:id)
          return unless module_ids_to_destroy.present?

          ::CanvasInstructure::Module
            .where(lms_id: module_ids_to_destroy)
            .destroy_all
          puts "--------finished destroying diff modules for course #{course.lms_id}----------"
        end
      end
    end
  end
end
