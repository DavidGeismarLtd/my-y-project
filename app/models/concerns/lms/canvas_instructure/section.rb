module Lms
  module CanvasInstructure
    module Section
      extend ActiveSupport::Concern

      def retrieve_from_lms
        # method tor retrieve session_object from LMS
        account.lms_client.section(lms_id)
      end

      def learners_from_lms
        # method to retrieve all the session object registered users
      end

      def fully_booked_on_lms?
        # session_from_lms = retrieve_from_lms
        # return false unless session_from_lms.hasUserLimit

        # return false unless session_from_lms.userLimit

        # learners_from_lms.count >= session_from_lms.userLimit
      end

      def available_seats_on_lms?
        !fully_booked_on_lms?
      end

      class_methods do
        def upsert_from_canvas_instructure(lms_section, account)
          course = ::CanvasInstructure::Course.find_by(
            lms_id: lms_section.course_id.to_s,
            account_id: account.id
          )

          if course
            upsert({
                     start_date: lms_section.start_at,
                     end_date: lms_section.end_at,
                     lms_name: lms_section.name,
                     lms_id: lms_section.id,
                     lms_data: lms_section,
                     course_id: course.id,
                     account_id: account.id
                   },
                   unique_by: %i[lms_id account_id])
          else
            Sentry.capture_message(
              'No corresponding course found for section. lms_section.id'
            )
          end
        end
      end
    end
  end
end
