module Lms
  module Moodle
    module Course
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_course, account)
          base_attributes = {
            lms_data: lms_course,
            lms_id: lms_course['id'],
            lms_name: lms_course['displayname'],
            account_id: account.id
          }
          existing_course = find_by(lms_id: lms_course['id'], account_id: account.id)
          if existing_course
            existing_course.update!(base_attributes)
            existing_course
          else
            create(base_attributes.merge(moodle_translatable_attributes(lms_course, account)))
          end
        end

        def moodle_translatable_attributes(lms_course, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_course['displayname']
          end
        end
      end
    end
  end
end
