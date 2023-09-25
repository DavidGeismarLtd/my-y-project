module Lms
  module Moodle
    module Section
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_moodle(lms_section, course, index)
          base_attributes = {
            lms_data: lms_section,
            lms_id: lms_section['id'],
            lms_name: lms_section['name'],
            account_id: course.account.id,
            course_id: course.id,
            position: index
          }
          existing_section = find_by(lms_id: lms_section['id'], course_id: course.id)
          if existing_section
            existing_section.update!(base_attributes)
          else
            create(base_attributes.merge(moodle_section_translatable_attributes(lms_section, course.account)))
          end
        end

        # we initialize each language with what's sent from LMS
        def moodle_section_translatable_attributes(lms_section, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_title_#{language_code}"] = lms_section['name']
          end
        end
      end
    end
  end
end
