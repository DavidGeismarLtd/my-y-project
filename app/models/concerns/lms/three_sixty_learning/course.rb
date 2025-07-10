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
        def upsert_from_360(lms_course, account)
          duration_in_minutes = lms_course.courseDuration || 0
          base_attributes = {
            lms_data: lms_course,
            lms_id: lms_course._id,
            lms_name: lms_course.name,
            duration_in_minutes:
          }
          existing_course = find_by(lms_id: lms_course._id, account_id: account.id)
          if existing_course
            existing_course.update!(base_attributes)
          else
            extra_attributes = translatable_attributes_for(lms_course, account).merge!(duration_in_minutes:, account:)
            create(base_attributes.merge(extra_attributes))
          end
        end

        # we initialize each language with what's sent from LMS
        def translatable_attributes_for(lms_course, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["description_#{language_code}"] = Nokogiri::HTML(lms_course.description).text
            hash["yunoo_title_#{language_code}"] = lms_course.name
          end
        end
      end
    end
  end
end
