# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Course
    extend ActiveSupport::Concern

    class_methods do
      def tenant(account_id)
        return Account.find(account_id) if account_id

        ActsAsTenant.current_tenant
      end

      def import_from_360(account_id = nil)
        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        ActsAsTenant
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

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        course = find_by_lms_id(lms_id)
        return create!(attributes) unless course

        course.update!(attributes)
        course
      end

      def find_by_lms_id(lms_course_id)
        where(
          'lms_data @> ?',
          { _id: lms_course_id }.to_json
        ).first
      end
    end
  end
end
