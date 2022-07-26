# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Course
    class ExceededProcessableRemoteCoursesLimit < StandardError; end
    PROCESSABLE_REMOTE_COURSES_LIMIT = 600
    extend ActiveSupport::Concern
    include Resource
    class_methods do
      def import_from_360(account_id = nil)
        return @remote_courses if @remote_courses.present?

        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        @remote_courses = ActsAsTenant
                          .current_tenant
                          .lms_client
                          .retrieve_courses

        if @remote_courses.count > PROCESSABLE_REMOTE_COURSES_LIMIT
          raise ExceededProcessableRemoteCoursesLimit, "#{@remote_courses.count} courses received"
        end

        @remote_courses
      end

      def create_or_update_from_360(lms_course)
        find_by_lms_id_and_upsert(
          lms_course._id,
          lms_data: lms_course
        )
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        course = find_by_lms_id(lms_id)
        unless course
          return create!(
            attributes.merge(
              yunoo_title: attributes[:lms_data].name
            )
          )
        end

        course.update!(attributes)
        course
      end
    end
  end
end
