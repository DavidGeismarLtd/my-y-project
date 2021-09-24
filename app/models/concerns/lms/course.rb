# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  # During import courses that are delete on 360 are automatically deleted here too
  module Course
    extend ActiveSupport::Concern
    include Resource
    class_methods do
      def import_from_360(account_id = nil)
        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        @imported_courses = ActsAsTenant
                            .current_tenant
                            .lms_client
                            .get_courses
      end

      def create_or_update_from_360(lms_course)
        find_by_lms_id_and_upsert(
          lms_course._id,
          lms_data: lms_course
        )
      end

      def destroy_diff
        # diff between course I have internally and course from import
        courses__ids_to_delete = ::Course.all.map(&:_id) - @imported_courses.map(&:_id)
        binding.pry
        if courses__ids_to_delete.present?
          courses_to_delete = find_by_lms_id(courses__ids_to_delete)
          # this will destroy all associated course_programs
          courses_to_delete.destroy_all
        end
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        course = find_by_lms_id(lms_id)
        return create!(attributes) unless course

        course.update!(attributes)
        course
      end
    end
  end
end
