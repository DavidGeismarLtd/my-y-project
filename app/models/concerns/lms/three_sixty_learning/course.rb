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
        def create_or_update_from_360(lms_course, account_id)
          find_by_lms_id_and_upsert(
            lms_course._id,
            lms_data: lms_course,
            account_id:
          )
        end

        def find_by_lms_id_and_upsert(lms_id, attributes = {})
          course = find_by(
            lms_id:,
            account_id: attributes[:account_id]
          )
          unless course
            return create!(
              attributes.merge(
                yunoo_title: attributes[:lms_data].name,
                account_id: attributes[:account_id],
                lms_id:
              )
            )
          end

          course.update!(attributes)
          course
        end
      end
    end
  end
end
